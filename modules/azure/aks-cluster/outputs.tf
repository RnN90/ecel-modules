output "id" {
  value       = azurerm_kubernetes_cluster.this.id
  description = "ID do recurso do cluster AKS."
}

output "name" {
  value       = azurerm_kubernetes_cluster.this.name
  description = "Nome do cluster AKS."
}

output "location" {
  value       = azurerm_kubernetes_cluster.this.location
  description = "Região Azure do cluster AKS."
}

output "resource_group_name" {
  value       = azurerm_kubernetes_cluster.this.resource_group_name
  description = "Nome do Resource Group do cluster AKS."
}

output "node_resource_group" {
  value       = azurerm_kubernetes_cluster.this.node_resource_group
  description = "Nome do Resource Group gerenciado pelo AKS para infraestrutura dos nós."
}

output "node_resource_group_id" {
  value       = azurerm_kubernetes_cluster.this.node_resource_group_id
  description = "ID do Resource Group gerenciado pelo AKS para infraestrutura dos nós."
}

output "fqdn" {
  value       = azurerm_kubernetes_cluster.this.fqdn
  description = "FQDN do API Server do cluster AKS."
}

output "private_fqdn" {
  value       = azurerm_kubernetes_cluster.this.private_fqdn
  description = "FQDN privado do API Server quando private_cluster_enabled = true."
}

output "portal_fqdn" {
  value       = azurerm_kubernetes_cluster.this.portal_fqdn
  description = "FQDN de acesso do portal Azure para o cluster AKS."
}

output "current_kubernetes_version" {
  value       = azurerm_kubernetes_cluster.this.current_kubernetes_version
  description = "Versão efetiva do Kubernetes em execução no cluster."
}

output "oidc_issuer_url" {
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
  description = "URL do OIDC Issuer para configuração de Federated Identity Credentials (Workload Identity)."
}

output "identity" {
  value = {
    type         = azurerm_kubernetes_cluster.this.identity[0].type
    principal_id = azurerm_kubernetes_cluster.this.identity[0].principal_id
    tenant_id    = azurerm_kubernetes_cluster.this.identity[0].tenant_id
    identity_ids = azurerm_kubernetes_cluster.this.identity[0].identity_ids
  }
  description = "Atributos da Managed Identity do control plane do cluster AKS."
}

output "kubelet_identity" {
  value = length(azurerm_kubernetes_cluster.this.kubelet_identity) > 0 ? {
    client_id                 = azurerm_kubernetes_cluster.this.kubelet_identity[0].client_id
    object_id                 = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
    user_assigned_identity_id = azurerm_kubernetes_cluster.this.kubelet_identity[0].user_assigned_identity_id
  } : null
  description = "Atributos da Managed Identity do kubelet para concessão de permissões externas (ex.: AcrPull)."
}

output "user_node_pools" {
  value = {
    for k, pool in azurerm_kubernetes_cluster_node_pool.user : k => {
      id      = pool.id
      name    = pool.name
      mode    = pool.mode
      vm_size = pool.vm_size
    }
  }
  description = "Mapa com os identificadores e metadados dos User Node Pools gerenciados."
}
