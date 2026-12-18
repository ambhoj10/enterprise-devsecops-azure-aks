output "id" {
  description = "PostgreSQL Flexible Server resource ID"
  value       = azurerm_postgresql_flexible_server.this.id
}

output "name" {
  description = "PostgreSQL Flexible Server name"
  value       = azurerm_postgresql_flexible_server.this.name
}

output "fqdn" {
  description = "PostgreSQL Flexible Server fully qualified domain name"
  value       = azurerm_postgresql_flexible_server.this.fqdn
}

output "database_name" {
  description = "ReleaseGuard application database name"
  value       = azurerm_postgresql_flexible_server_database.releaseguard.name
}
