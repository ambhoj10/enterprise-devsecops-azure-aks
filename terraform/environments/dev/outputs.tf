
output "resource_group_name" {
  description = "Development resource group name"
  value       = azurerm_resource_group.dev.name
}

output "vnet_id" {
  description = "Development virtual network ID"
  value       = module.networking.vnet_id
}

output "vnet_name" {
  description = "Development virtual network name"
  value       = module.networking.vnet_name
}

output "aks_subnet_id" {
  description = "AKS node subnet ID"
  value       = module.networking.aks_subnet_id
}

output "aks_nsg_id" {
  description = "AKS subnet network security group ID"
  value       = module.networking.aks_nsg_id
}

