output "resource_group_name" {
  description = "Resource group hosting Terraform state infrastructure"
  value       = azurerm_resource_group.tfstate.name
}

output "storage_account_name" {
  description = "Terraform state storage account name"
  value       = azurerm_storage_account.tfstate.name
}

output "storage_account_id" {
  description = "Terraform state storage account resource ID"
  value       = azurerm_storage_account.tfstate.id
}

output "state_container_names" {
  description = "Terraform state containers"
  value = {
    for name, container in azurerm_storage_container.tfstate :
    name => container.name
  }
}

output "state_container_ids" {
  description = "Resource IDs of Terraform state containers"
  value = {
    for name, container in azurerm_storage_container.tfstate :
    name => container.id
  }
}

output "storage_blob_endpoint" {
  description = "Primary blob endpoint for Terraform state storage"
  value       = azurerm_storage_account.tfstate.primary_blob_endpoint
}

output "monthly_budget_amount" {
  description = "Configured monthly Azure budget"
  value       = var.monthly_budget
}

output "budget_name" {
  description = "Azure subscription budget name"
  value       = azurerm_consumption_budget_subscription.monthly.name
}
