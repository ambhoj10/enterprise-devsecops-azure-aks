
# Dedicated managed identity for ReleaseGuard Gateway TLS.
# Authenticates to Azure Key Vault using AKS Workload Identity.

resource "azurerm_user_assigned_identity" "gateway_tls" {
  name                = "id-releaseguard-dev-gateway-tls"
  location            = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name

  tags = var.tags
}

# Bind the Kubernetes ServiceAccount to the Azure identity.
resource "azurerm_federated_identity_credential" "gateway_tls" {
  name                = "fic-releaseguard-dev-gateway-tls"
  resource_group_name = azurerm_resource_group.dev.name
  parent_id           = azurerm_user_assigned_identity.gateway_tls.id

  audience = [
    "api://AzureADTokenExchange"
  ]

  issuer  = data.azurerm_kubernetes_cluster.gateway_tls.oidc_issuer_url
  subject = "system:serviceaccount:releaseguard:releaseguard-gateway-tls"
}

# Read the existing AKS OIDC issuer.
data "azurerm_kubernetes_cluster" "gateway_tls" {
  name                = "aks-devsecops-dev-ci"
  resource_group_name = azurerm_resource_group.dev.name

  depends_on = [module.aks]
}

output "gateway_tls_identity_client_id" {
  description = "Client ID for Gateway TLS Workload Identity"
  value       = azurerm_user_assigned_identity.gateway_tls.client_id
}

output "gateway_tls_identity_principal_id" {
  description = "Principal ID for Gateway TLS Key Vault RBAC"
  value       = azurerm_user_assigned_identity.gateway_tls.principal_id
}

