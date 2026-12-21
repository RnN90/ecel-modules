# Module Design Specification (MDS) — `azure/apim-standard-v2`

## 1. Objetivo, Escopo e Fronteiras

Disponibilizar uma instância **Azure API Management (`StandardV2`)** reutilizável, segura por padrão (*Secure Defaults*) e compatível com **Outbound VNet Integration** para alcançar backends privados (como Internal Load Balancers de clusters AKS privados).

- **Gerenciado pelo módulo:** `azurerm_api_management` (`StandardV2_*`), Managed Identity, hardening TLS/SSL e `azurerm_monitor_diagnostic_setting` opcional.
- **Fora do escopo (responsabilidade da composição consumidora):** Resource Group, VNet, Subnet delegada (`Microsoft.Web/serverFarms`), NSGs, Private DNS, APIs, Operations, Backends, Products, Named Values, Policies XML e `azurerm_role_assignment`.
- **Decisão de fronteira:** Separar a instância APIM da configuração de APIs/Policies evita um módulo monolítico, preserva lifecycles independentes (plataforma vs. releases de API) e reduz o *blast radius*.

## 2. Rede e Segurança

- **Outbound VNet Integration:** Quando `subnet_id != null`, configura `virtual_network_type = "External"` + `virtual_network_configuration { subnet_id }`. A API Azure exige que a subnet delegada (`Microsoft.Web/serverFarms`) possua um **Network Security Group (NSG) associado** (`NetworkSecurityGroupNotFound` caso contrário). O endpoint de entrada do APIM permanece acessível externamente (`public_network_access_enabled = true`, exigido na criação de SKUs v2); portanto, Outbound VNet Integration **não** equivale a isolamento privado de entrada.
- **Hardening e Idempotência:** SSL 3.0, TLS 1.0, TLS 1.1 e 3DES desabilitados no frontend e backend; `min_api_version` tem default `null` porque o tier `StandardV2` omite esse atributo na leitura da API Azure (definir valor padrão causaria drift contínuo no `plan`). Zero credenciais ou subscription keys expostas em outputs.

## 3. Lifecycle, Soft-Delete e Limitações

- **Soft-Delete:** A exclusão de uma instância `StandardV2` aciona o *soft-delete* do Azure API Management. A recriação com o mesmo nome na mesma região falha (`ServiceAlreadyExistsInSoftDeletedState`) até que o serviço seja purgado (`az apim deletedservice purge` ou `DELETE .../deletedservices/{serviceName}?api-version=2024-05-01`) ou o período de retenção expire.
- **Responsabilidade:** O módulo **não** executa `local-exec` para purge automático; o purge controlado pertence ao workflow operacional de Cleanup/reconciliação ou à configuração do provider no root module.
- **Replacement / Rollback:** Alterações de `name`, `location`, `resource_group_name` ou transição de `virtual_network_type` (`None` → `External`) forçam replacement; alterações de capacidade `StandardV2_N` atualizam in-place.

## 4. Maturidade e Critérios de Aceite

- **Maturidade atual:** **`CLOUD VALIDATED`** (Níveis 1–4 aprovados em `eastus2` com `azurerm 5.16.0`: cenários Basic e Enterprise com Outbound VNet Integration até backend privado ACI, testes autorizados `HTTP 200` e não autorizados `HTTP 401`, idempotência `0/0/0`, Diagnostic Settings, Cleanup e purge de soft-delete).
