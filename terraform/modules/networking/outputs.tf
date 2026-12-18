
output "vnet_id" {
  description = "Virtual network resource ID"
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Virtual network name"
  value       = azurerm_virtual_network.this.name
}

output "aks_subnet_id" {
  description = "AKS node subnet resource ID"
  value       = azurerm_subnet.aks.id
}

output "aks_nsg_id" {
  description = "AKS Network Security Group resource ID"
  value       = azurerm_network_security_group.aks.id
}

output "postgres_subnet_id" {
  description = "Dedicated PostgreSQL Flexible Server subnet resource ID"
  value       = azurerm_subnet.postgres.id
}
