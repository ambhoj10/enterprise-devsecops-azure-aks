
output "resource_group_name" {
  description = "Development resource group name"
  value       = azurerm_resource_group.dev.name
}

# Networking
output "vnet_id" {
  description = "Development VNet ID"
  value       = module.networking.vnet_id
}

output "vnet_name" {
  description = "Development VNet name"
  value       = module.networking.vnet_name
}

output "aks_subnet_id" {
  description = "AKS node subnet ID"
  value       = module.networking.aks_subnet_id
}

output "aks_nsg_id" {
  description = "AKS subnet NSG ID"
  value       = module.networking.aks_nsg_id
}

# Azure Container Registry
output "acr_id" {
  description = "Container Registry resource ID"
  value       = module.acr.id
}

output "acr_name" {
  description = "Container Registry name"
  value       = module.acr.name
}

output "acr_login_server" {
  description = "Container Registry login server"
  value       = module.acr.login_server
}

# Azure Key Vault
output "keyvault_id" {
  description = "Key Vault resource ID"
  value       = module.keyvault.id
}

output "keyvault_name" {
  description = "Key Vault name"
  value       = module.keyvault.name
}

output "keyvault_uri" {
  description = "Key Vault URI"
  value       = module.keyvault.vault_uri
}

