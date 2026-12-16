
# Current Azure subscription
data "azurerm_subscription" "current" {}

# Monthly subscription budget
resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "budget-devsecops-monthly"
  subscription_id = data.azurerm_subscription.current.id

  amount     = var.monthly_budget
  time_grain = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  dynamic "notification" {
    for_each = toset([50, 75, 90, 100])

    content {
      enabled        = true
      threshold      = notification.value
      operator       = "GreaterThanOrEqualTo"
      threshold_type = "Actual"
      contact_emails = var.budget_alert_emails
    }
  }
}

# Resource group for Terraform state infrastructure
resource "azurerm_resource_group" "tfstate" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Secure Terraform state storage account
resource "azurerm_storage_account" "tfstate" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.tfstate.name
  location                 = azurerm_resource_group.tfstate.location
  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "ZRS"

  # Storage security configuration
  https_traffic_only_enabled        = true
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  shared_access_key_enabled         = false
  default_to_oauth_authentication   = true
  public_network_access_enabled     = true
  infrastructure_encryption_enabled = true

  # Network access for Microsoft-hosted Azure DevOps agents
  network_rules {
    default_action = "Allow"
    bypass         = ["None"]
  }

  # State versioning and recovery protection
  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 14
    }

    container_delete_retention_policy {
      days = 14
    }
  }

  # Prevent accidental destruction through Terraform
  lifecycle {
    prevent_destroy = true
  }

  tags = var.tags
}

# Separate state containers for each environment
resource "azurerm_storage_container" "tfstate" {
  for_each = var.state_containers

  name                  = each.value
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# Protect Terraform state storage from accidental deletion
resource "azurerm_management_lock" "tfstate" {
  name       = "lock-terraform-state-storage"
  scope      = azurerm_storage_account.tfstate.id
  lock_level = "CanNotDelete"
  notes      = "Protects critical Terraform state infrastructure from accidental deletion."

  depends_on = [
    azurerm_storage_container.tfstate,
    azurerm_role_assignment.bootstrap_state_access
  ]
}

# Grant bootstrap administrator access to Terraform state
resource "azurerm_role_assignment" "bootstrap_state_access" {
  scope                = azurerm_storage_container.tfstate["bootstrap"].id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.bootstrap_admin_object_id
}

