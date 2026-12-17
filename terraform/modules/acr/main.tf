
resource "azurerm_container_registry" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location

  sku           = "Basic"
  admin_enabled = false

  # Dev lab: Basic SKU uses a public registry endpoint.
  # Registry access still requires authentication and RBAC.
  public_network_access_enabled = true

  tags = var.tags
}

