# Dedicated user-assigned managed identity for AKS control plane
resource "azurerm_user_assigned_identity" "aks_control_plane" {
  name                = "id-aks-devsecops-dev-ci"
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location

  tags = var.tags
}

# Grant AKS control plane networking permissions
# Scope is limited to the existing AKS subnet.
resource "azurerm_role_assignment" "aks_subnet_network_contributor" {
  scope                = module.networking.aks_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.aks_control_plane.principal_id
  principal_type       = "ServicePrincipal"
}
