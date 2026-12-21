# Module Design Specification (MDS) — `azure/apim-standard-v2`

## 1. Objetivo, Escopo e Fronteiras

Disponibilizar uma instância **Azure API Management (`StandardV2`)** reutilizável, segura por padrão (*Secure Defaults*) e compatível com **Outbound VNet Integration** para alcançar backends privados (como Internal Load Balancers de clusters AKS privados).

- **Gerenciado pelo módulo:** `azurerm_api_management` (`StandardV2_*`), Managed Identity, hardening TLS/SSL e `azurerm_monitor_diagnostic_setting` opcional.
- **Fora do escopo (responsabilidade da composição consumidora):** Resource Group, VNet, Subnet delegada (`Microsoft.Web/serverFarms`), NSGs, Private DNS, APIs, Operations, Backends, Products, Named Values, Policies XML e `azurerm_role_assignment`.
- **Decisão de fronteira:** Separar a instância APIM da configuração de APIs/Policies evita um módulo monolítico, preserva lifecycles independentes (plataforma vs. releases de API) e reduz o *blast radius*.

## 2. Rede e Segurança

- **Outbound VNet Integration:** Quando `subnet_id != null`, configura `virtual_network_type = "External"` + `virtual_network_configuration { subnet_id }`. O endpoint de entrada do APIM permanece acessível externamente (`public_network_access_enabled = true`, exigido na criação de SKUs v2 pela API Azure); portanto, Outbound VNet Integration **não** equivale a isolamento privado de entrada (Inbound Private Endpoint requer configuração complementar).
- **Hardening:** SSL 3.0, TLS 1.0, TLS 1.1 e 3DES desabilitados no frontend e backend; `min_api_version = "2021-08-01"` por padrão; zero credenciais ou subscription keys expostas em outputs.

## 3. Lifecycle, Soft-Delete e Limitações

- **Soft-Delete:** A exclusão de uma instância `StandardV2` aciona o *soft-delete* do Azure API Management. A recriação com o mesmo nome na mesma região falha (`ServiceAlreadyExistsInSoftDeletedState`) até que o serviço seja purgado (`az apim deletedservice purge` ou `DELETE .../deletedservices/{serviceName}?api-version=2024-05-01`) ou o período de retenção expire.
- **Responsabilidade:** O módulo **não** executa `local-exec` para purge automático; o purge controlado pertence ao workflow operacional de Cleanup/reconciliação ou à configuração do provider no root module.
- **Replacement / Rollback:** Alterações de `name`, `location` ou `resource_group_name` forçam replacement; alterações de `sku_name` (capacidade `StandardV2_N`) e `subnet_id` atualizam in-place conforme suporte da API Azure.

## 4. Maturidade e Critérios de Aceite

- **Maturidade atual:** `IMPLEMENTED` → candidata a `CONTRACT VALIDATED` após aprovação dos Níveis 1–3 (`terraform test` mockado + composição). Promoção a `CLOUD VALIDATED` exige homologação real em Azure (Nível 4) com Cleanup e reconciliação integral.
