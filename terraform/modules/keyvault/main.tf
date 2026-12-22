
resource "azurerm_key_vault" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id

  sku_name = "standard"

  # Microsoft Entra ID authentication and Azure RBAC
  rbac_authorization_enabled = true

  # Protect against accidental deletion
  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  # Public endpoint enabled with restricted network access
  public_network_access_enabled = true

  # Deny all traffic except explicitly allowed IP ranges
  network_acls {
    bypass         = "None"
    default_action = "Deny"
    ip_rules       = var.allowed_ip_ranges
  }

  tags = var.tags
}

