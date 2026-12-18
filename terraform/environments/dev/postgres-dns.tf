# Private DNS zone for ReleaseGuard PostgreSQL Flexible Server.
# Dedicated to the Dev environment.

resource "azurerm_private_dns_zone" "postgres" {
  name                = "dev.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.dev.name

  tags = var.tags
}

# Link the PostgreSQL private DNS zone to the existing Dev VNet.
# AKS workloads in this VNet can resolve PostgreSQL hostnames.

resource "azurerm_private_dns_zone_virtual_network_link" "postgres" {
  name                  = "link-postgres-dev-ci"
  resource_group_name   = azurerm_resource_group.dev.name
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = module.networking.vnet_id

  registration_enabled = false

  tags = var.tags
}
