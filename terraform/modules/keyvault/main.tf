
resource "azurerm_key_vault" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id

  sku_name = "standard"

  # Use Microsoft Entra ID and Azure RBAC
  rbac_authorization_enabled = true

  # Protect against accidental deletion
  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  # Public endpoint exists, but network access is denied by default
  public_network_access_enabled = true

  network_acls {
    bypass         = "None"
    default_action = "Deny"
  }

  tags = var.tags
}

