# Phase 02 — GSD Context: Module Engineering Framework & Lifecycle

## 1. Propósito da Fase

Estabelecer a fundação de engenharia reutilizável, segura, reproduzível e de padrão enterprise para permitir a expansão independente do catálogo `ecel-modules` sob a estratégia **Module-First Engineering**, sem quebrar a compatibilidade dos consumidores `AWS-001` e `AZURE-001` e sem criar frameworks concorrentes.

## 2. Escopo e Fronteiras

- **Dentro do escopo de execução futura (pós-aprovação do plano):**
  - Regularização/tratamento das exceções `RS-003`/`ECEL-FND-013`, `DECISION-06` e `AVD-AZU-0010` antes de `2026-12-28`.
  - Evolução do modelo de metadata e `foundation.rego` no `ecel-template` com backward compatibility e adoção opt-in.
  - Definição do Module Golden Path, evolução do Module Lifecycle (promoção e regressão) e estratégia de testes independentes em 5 níveis.
  - Validação da fundação e preparação das dependências da Onda 1 de módulos.
- **Fora do escopo da Phase 02:**
  - Implementação de novos módulos Terraform (`VNet`, `VPC`, `AKS`, `EKS`, `Key Vault`, `KMS`, etc.).
  - Alteração de contratos, HCL ou lockfiles dos 11 módulos existentes (salvo decisão explícita e aprovada sobre `AVD-AZU-0010`).
  - Alteração nos repositórios `AWS-001` e `AZURE-001` ou execução de Deploy/Cleanup.
  - Versionamento independente por módulo ou adoção obrigatória de Terraform Registry (`ADR-015` preservada).

## 3. Decisões Técnicas Resolvidas (Padrões ECEL)

1. **Consolidação em 4 planos:** As 6 áreas orientativas foram consolidadas em 4 planos coesos (`02.1` Segurança, `02.2` Metadata/Governança, `02.3` Golden Path/Lifecycle/Testes, `02.4` Aceite & Onda 1) para reduzir overhead de PRs mantendo segregação por repositório owner.
2. **Single Source of Truth:** Mudanças em `foundation.rego` e no Quality Framework nascem primeiro em `RnN90/ecel-template`; padrões de módulos nascem em `RnN90/ecel-modules`; decisões globais em `RnN90/ecel`.
3. **Separação Metadata vs Tags vs Contrato de Módulo:**
   - *Metadata do projeto* (`metadata.json` / `foundation.rego`): governança do consumidor/repositório.
   - *Tags dos recursos cloud* (`tags` / `default_tags`): atributos operacionais/FinOps aplicados pelo root module.
   - *Contrato do módulo* (`variables.tf` / `outputs.tf`): não exige `lab_id` nem campos específicos de projeto consumidor.
4. **Adoção opt-in:** `AWS-001` e `AZURE-001` não sofrem migração compulsória de snapshots ou referências de módulos.
5. **CI convencional sem credenciais cloud:** Níveis 1–3 rodam sem credenciais AWS/Azure; Nível 4 (Cloud Integration) usará workflows dedicados e isolados mediante aprovação específica.

## 4. Decisões Estratégicas Aprovadas (Rodada de Aprovação do Plan 02.1)

1. **`DECISION-02-A` — `RS-003` / `ECEL-FND-013` (Gitleaks):** Autorizada auditoria isolada de `gitleaks v8.30.1`; priorizar Gitleaks se elegível, ou avaliar alternativa apenas se não houver versão elegível. Gate `G07` corrigido para validar expiração (`valid_until`), registros ausentes/inválidos e credenciais cloud. *(Resultado da auditoria em 19/12/2026: `v8.30.1` possui 79 vulnerabilidades — 1 CRITICAL e 43 HIGH — e é inelegível; requer decisão humana entre renovação datada ou scanner alternativo antes de `28/12/2026`.)*
2. **`DECISION-02-B` — `DECISION-06` (`TFLint 0.66.0` & `Trivy 0.77.0`):** Avaliar separadamente `TFLint` e `Trivy` (referência `AZ-CD-06` do `AZURE-001`); corrigir `rb002_guard` em `portable_quality.py`; não renovar automaticamente.
3. **`DECISION-02-C` — `AVD-AZU-0010` (`function-app-flex`):** Preservar implementação, contratos e `AZURE-001` (`0b0aebb`); não habilitar `AzureServices` bypass; registrar no roadmap avaliação futura de Private Endpoint + `public_network_access_enabled = false`.
4. **`DECISION-02-D` — Modelo Genérico de Metadata (implementação no Plan `02.2`):** Aprovados conceitualmente perfis `lab`, `enterprise`, `platform`, `module-catalog` e atributos (`program`, `project_type`, `project_id`, `owner`, `environment`, `cost_center`, `region`, `data_classification`, `budget_usd`, `lab_id` obrigatório somente quando `project_type == "lab"`), sem fallbacks permissivos e com adoção opt-in.
