# Quality Framework ECEL: comandos locais e de CI.
# Os valores padrão mantêm a instalação, os caches e as evidências em local/, fora do Git.
PYTHON ?= python3
TOOLCHAIN_ROOT ?= $(CURDIR)/local/quality
QUALITY_CACHE ?= $(CURDIR)/local/cache
QUALITY_EVIDENCE ?= $(CURDIR)/local/evidence
QUALITY_PROJECT ?= $(CURDIR)/tests/fixtures/contract
POLICY_ENGINE ?= opa

.PHONY: help repository-check bootstrap-quality quality quality-security

help:
	@echo "make repository-check   Verifica arquivos obrigatórios, caminhos privados e pinning de actions/módulos"
	@echo "make bootstrap-quality  Baixa, verifica e instala a toolchain fixada em TOOLCHAIN_ROOT (prefixo novo)"
	@echo "make quality            Executa os Quality Gates com a toolchain verificada"
	@echo "make quality-security   Audita os binários da toolchain; findings mantêm exit code não zero"

repository-check:
	$(PYTHON) -B scripts/repository_checks.py --root "$(CURDIR)"

bootstrap-quality:
	$(PYTHON) -B scripts/bootstrap_quality.py --prefix "$(TOOLCHAIN_ROOT)" --cache-dir "$(QUALITY_CACHE)/artifacts" --policy-engine "$(POLICY_ENGINE)"

quality:
	$(PYTHON) -B scripts/repository_profile.py --repo-root "$(CURDIR)" --project "$(QUALITY_PROJECT)" --toolchain-root "$(TOOLCHAIN_ROOT)" --cache-dir "$(QUALITY_CACHE)" --evidence "$(QUALITY_EVIDENCE)"

quality-security:
	$(PYTHON) -B scripts/audit_quality_tools.py --toolchain-root "$(TOOLCHAIN_ROOT)" --cache-dir "$(QUALITY_CACHE)" --evidence "$(QUALITY_EVIDENCE)/toolchain-security" --trusted-local-inputs
