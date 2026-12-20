# Nível 3 — Composition Testing (plan-only com mock_provider, sem credenciais cloud).
mock_provider "azurerm" {
  override_during = plan
  override_data {
    target = module.aks.data.azurerm_client_config.current
    values = {
      tenant_id = "00000000-0000-0000-0000-000000000000"
    }
  }
}

run "composition_with_external_dependencies" {
  command = plan

  module {
    source = "./tests/fixtures/composition"
  }

  assert {
    condition = (
      output.aks_identity_type == "UserAssigned" &&
      length(output.aks_user_node_pools) == 1 &&
      contains(keys(output.aks_user_node_pools), "apps")
    )
    error_message = "Composição de rede, identidade, DNS privado e observabilidade com AKS falhou."
  }
}
