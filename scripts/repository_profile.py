#!/usr/bin/env python3
"""Adapter de aplicabilidade do catálogo de módulos: executa os gates Terraform existentes e registra N/A explícitos."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from portable_quality import PortableToolchain
from quality_gates import commands, conformance, run
from remote_scanner_guard import check as remote_check


class CatalogToolchain(PortableToolchain):
    """No runner, a execução de TFLint/Trivy é decidida pela DECISION-06 vinculada a este catálogo
    (governance/remote-scanner-acceptance.json), pelo mesmo hook do AWS-001; localmente, RS-001 inalterado.
    Uma recusa vira BLOCKED antes de qualquer execução dos scanners."""

    def require_local_risk_acceptance(self, *, trusted_inputs=False):
        if os.environ.get('GITHUB_ACTIONS', '').lower() == 'true':
            result = remote_check(self.receipt['tools'], self.environment(), dict(os.environ))
            for warning in result['warnings']:
                print('::warning title=DECISION-06::' + warning, file=sys.stderr)
            return result
        return super().require_local_risk_acceptance(trusted_inputs=trusted_inputs)


def gate_result(target, evidence, gate, portable):
    """Executa um gate e devolve o status registrado pelo framework (PASS, FAIL, BLOCKED ou DEFERRED), nunca
    inferido do exit code: DEFERRED sai com 0 e jamais conta como PASS."""
    code = run(target, evidence, gate, portable=portable, trusted_local_inputs=True)
    try:
        (item,) = [r for r in json.loads((evidence / 'results.json').read_text()) if r['gate'] == gate]
    except (OSError, ValueError):
        return {'gate': gate, 'status': 'BLOCKED', 'reason': 'Resultado do gate ausente ou ambíguo', 'exit_code': code}
    return {key: item[key] for key in ('gate', 'status', 'reason', 'exit_code', 'finding', 'valid_until') if key in item}

def publishable_copy(repo, destination):
    """Copia somente arquivos versionáveis (rastreados ou não ignorados), excluindo local/, caches e a toolchain."""
    listed = subprocess.run(['git', '-C', str(repo), 'ls-files', '-z', '--cached', '--others', '--exclude-standard'],
                            capture_output=True, check=True, timeout=60).stdout
    if destination.exists():
        shutil.rmtree(destination)
    for relative in filter(None, listed.decode().split('\0')):
        source = repo / relative
        if source.is_file() and not source.is_symlink():
            target = destination / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, target)
    return destination


SELECTED = {'terraform-fmt', 'terraform-validate', 'terraform-lint', 'terraform-security', 'policy', 'secrets', 'documentation'}


def validate(repo, project, prefix, cache, evidence):
    portable = CatalogToolchain(prefix, cache)
    portable.verify()
    results = []
    for gate in commands(project):
        if gate not in SELECTED:
            results.append({'gate': gate, 'status': 'NOT APPLICABLE', 'reason': 'Sem produto Python ou dependências uv neste catálogo'})
            continue
        # Secrets cobre todo o conteúdo versionável do repositório; os demais gates avaliam a fixture de contrato.
        if gate == 'secrets':
            try:
                target = publishable_copy(repo, evidence / 'secrets-input')
            except (OSError, subprocess.SubprocessError) as error:
                results.append({'gate': gate, 'status': 'BLOCKED', 'reason': f'Conteúdo versionável indisponível: {error}'})
                continue
        else:
            target = project
        results.append(gate_result(target, evidence / gate, gate, portable))
    result = subprocess.run([str(portable.tool('terraform')), f'-chdir={project}', 'test', '-no-color'],
                            env=portable.environment(), text=True, capture_output=True, timeout=120)
    evidence.mkdir(parents=True, exist_ok=True)
    (evidence / 'terraform-test.log').write_text(result.stdout + result.stderr + f'\nEXIT_CODE={result.returncode}\n')
    results.append({'gate': 'supplementary-module-contract', 'status': 'PASS' if result.returncode == 0 else 'FAIL',
                    'exit_code': result.returncode, 'scope': 'fixture plan-only sem provider externo; sem integração cloud'})
    for module in modules(repo):
        results.extend(validate_module(repo, module, portable, evidence / module.relative_to(repo)))
    (evidence / 'applicability-results.json').write_text(json.dumps(results, indent=2) + '\n')
    summary = conformance([r for r in results if r['status'] != 'NOT APPLICABLE'])
    (evidence / 'conformance.json').write_text(json.dumps(summary, indent=2, ensure_ascii=False) + '\n')
    for item in results:
        print(f"{item.get('target', 'fixture')}: {item['gate']}: {item['status']}")
    print(summary['summary'])
    return 1 if any(r['status'] == 'FAIL' for r in results) else 3 if any(r['status'] == 'BLOCKED' for r in results) else 0


# Gates Terraform de cada módulo publicado em modules/<cloud>/<nome>/. Policy (metadata de LAB) segue na fixture e
# secrets cobre todo o conteúdo versionável; nenhum módulo fica fora da descoberta.
MODULE_GATES = ('terraform-fmt', 'terraform-validate', 'terraform-lint', 'terraform-security', 'documentation')


def modules(repo):
    return sorted(path for path in (repo / 'modules').glob('*/*') if path.is_dir())


def initialize(module, portable, data_dir):
    """init -backend=false verificado pelo .terraform.lock.hcl do módulo (-lockfile=readonly).

    Com PROVIDER_MIRROR, os providers vêm somente do filesystem mirror; sem ele, do registry, conferidos pelos
    hashes do lock. Retorna None ou o motivo do bloqueio.
    """
    if not (module / '.terraform.lock.hcl').is_file():
        return 'Módulo sem .terraform.lock.hcl: providers não verificáveis'
    data_dir.mkdir(parents=True, exist_ok=True)
    env = portable.environment() | {'TF_DATA_DIR': str(data_dir), 'TF_IN_AUTOMATION': '1', 'CHECKPOINT_DISABLE': '1'}
    mirror = os.environ.get('PROVIDER_MIRROR')
    if mirror:
        config = data_dir.parent / 'terraform.rc'
        config.write_text('disable_checkpoint = true\nprovider_installation {\n  filesystem_mirror {\n'
                          f'    path = {json.dumps(str(Path(mirror).resolve()))}\n  }}\n}}\n')
        env['TF_CLI_CONFIG_FILE'] = str(config)
    result = subprocess.run([str(portable.tool('terraform')), f'-chdir={module}', 'init', '-backend=false',
                             '-input=false', '-lockfile=readonly', '-no-color'],
                            env=env, text=True, capture_output=True, timeout=300)
    (data_dir.parent / 'terraform-init.log').write_text(result.stdout + result.stderr + f'\nEXIT_CODE={result.returncode}\n')
    return None if result.returncode == 0 else f'terraform init falhou (exit {result.returncode})'


def validate_module(repo, module, portable, evidence):
    target = str(module.relative_to(repo))
    # Mesmo TF_DATA_DIR que quality_gates.run usa no gate terraform-validate.
    data_dir = evidence / 'terraform-validate' / 'terraform-data'
    blocked = initialize(module, portable, data_dir)
    results = []
    for gate in MODULE_GATES:
        if blocked and gate == 'terraform-validate':
            results.append({'gate': gate, 'target': target, 'status': 'BLOCKED', 'reason': blocked})
            continue
        results.append(gate_result(module, evidence / gate, gate, portable) | {'target': target})
    results.append({'gate': 'policy', 'target': target, 'status': 'NOT APPLICABLE',
                    'reason': 'Política sobre metadata de LAB, avaliada na fixture; módulos não têm metadata'})
    if blocked:
        results.append({'gate': 'module-contract', 'target': target, 'status': 'BLOCKED', 'reason': blocked})
        return results
    env = portable.environment() | {'TF_DATA_DIR': str(data_dir), 'TF_IN_AUTOMATION': '1', 'CHECKPOINT_DISABLE': '1'}
    if (data_dir.parent / 'terraform.rc').is_file():
        env['TF_CLI_CONFIG_FILE'] = str(data_dir.parent / 'terraform.rc')
    result = subprocess.run([str(portable.tool('terraform')), f'-chdir={module}', 'test', '-no-color'],
                            env=env, text=True, capture_output=True, timeout=300)
    (evidence / 'terraform-test.log').write_text(result.stdout + result.stderr + f'\nEXIT_CODE={result.returncode}\n')
    results.append({'gate': 'module-contract', 'target': target,
                    'status': 'PASS' if result.returncode == 0 else 'FAIL', 'exit_code': result.returncode,
                    'scope': 'terraform test plan-only com provider mock; sem integração cloud'})
    return results

if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--repo-root', type=Path, required=True)
    p.add_argument('--project', type=Path, required=True)
    p.add_argument('--toolchain-root', type=Path, required=True)
    p.add_argument('--cache-dir', type=Path, required=True)
    p.add_argument('--evidence', type=Path, required=True)
    a = p.parse_args()
    raise SystemExit(validate(a.repo_root.resolve(), a.project.resolve(), a.toolchain_root.resolve(), a.cache_dir.resolve(), a.evidence.resolve()))
