# ReleaseGuard - Azure Database for PostgreSQL Flexible Server
# Passwordless authentication using Microsoft Entra ID.

resource "azurerm_postgresql_flexible_server" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location

  # Database configuration
  version    = "16"
  sku_name   = "B_Standard_B1ms"
  storage_mb = 32768

  # Private VNet integration
  delegated_subnet_id = var.delegated_subnet_id
  private_dns_zone_id = var.private_dns_zone_id

  public_network_access_enabled = false

  # Microsoft Entra authentication only
  authentication {
    active_directory_auth_enabled = true
    password_auth_enabled         = false
    tenant_id                     = var.tenant_id
  }

  # Cost-conscious development configuration
  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  tags = var.tags
}

# ReleaseGuard application database
resource "azurerm_postgresql_flexible_server_database" "releaseguard" {
  name      = "releaseguard"
  server_id = azurerm_postgresql_flexible_server.this.id

  charset   = "UTF8"
  collation = "en_US.utf8"
}
# Assign the Microsoft Entra security group as PostgreSQL administrator.
# No administrator password or client secret is required.

resource "azurerm_postgresql_flexible_server_active_directory_administrator" "db_admins" {
  server_name         = azurerm_postgresql_flexible_server.this.name
  resource_group_name = var.resource_group_name

  tenant_id      = var.tenant_id
  object_id      = var.admin_group_object_id
  principal_name = var.admin_group_name
  principal_type = "Group"
}
