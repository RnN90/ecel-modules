#!/usr/bin/env python3
"""Adapter de aplicabilidade do catálogo de módulos: executa os gates Terraform existentes e registra N/A explícitos."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
from portable_quality import PortableToolchain
from quality_gates import commands, run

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
    portable = PortableToolchain(prefix, cache)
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
        code = run(target, evidence / gate, gate, portable=portable, trusted_local_inputs=True)
        results.append({'gate': gate, 'status': {0: 'PASS', 1: 'FAIL'}.get(code, 'BLOCKED'), 'exit_code': code})
    result = subprocess.run([str(portable.tool('terraform')), f'-chdir={project}', 'test', '-no-color'],
                            env=portable.environment(), text=True, capture_output=True, timeout=120)
    evidence.mkdir(parents=True, exist_ok=True)
    (evidence / 'terraform-test.log').write_text(result.stdout + result.stderr + f'\nEXIT_CODE={result.returncode}\n')
    results.append({'gate': 'supplementary-module-contract', 'status': 'PASS' if result.returncode == 0 else 'FAIL',
                    'exit_code': result.returncode, 'scope': 'fixture plan-only sem provider externo; sem integração cloud'})
    (evidence / 'applicability-results.json').write_text(json.dumps(results, indent=2) + '\n')
    for item in results:
        print(f"{item['gate']}: {item['status']}")
    return 1 if any(r['status'] == 'FAIL' for r in results) else 3 if any(r['status'] == 'BLOCKED' for r in results) else 0


if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--repo-root', type=Path, required=True)
    p.add_argument('--project', type=Path, required=True)
    p.add_argument('--toolchain-root', type=Path, required=True)
    p.add_argument('--cache-dir', type=Path, required=True)
    p.add_argument('--evidence', type=Path, required=True)
    a = p.parse_args()
    raise SystemExit(validate(a.repo_root.resolve(), a.project.resolve(), a.toolchain_root.resolve(), a.cache_dir.resolve(), a.evidence.resolve()))
