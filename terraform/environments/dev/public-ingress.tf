
# Dedicated static public IP for ReleaseGuard Dev ingress.
# Separate from the existing AKS outbound public IP.

resource "azurerm_public_ip" "releaseguard_ingress" {
  name                = "pip-releaseguard-dev-ingress"
  location            = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name

  allocation_method = "Static"
  sku               = "Standard"

  # Free Azure-provided DNS hostname.
  domain_name_label = "releaseguard-devsecops"

  tags = var.tags
}

# Allow the AKS control plane to attach this IP
# to its managed Load Balancer.

resource "azurerm_role_assignment" "aks_ingress_public_ip" {
  scope                = azurerm_public_ip.releaseguard_ingress.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.aks_control_plane.principal_id
  principal_type       = "ServicePrincipal"
}

output "releaseguard_ingress_public_ip" {
  description = "Static public IP reserved for ReleaseGuard ingress"
  value       = azurerm_public_ip.releaseguard_ingress.ip_address
}

