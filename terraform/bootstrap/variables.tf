variable "project_name" {
  description = "Name of the DevSecOps project"
  type        = string
  default     = "devsecops"
}

variable "location" {
  description = "Azure region for bootstrap resources"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource group for Terraform state infrastructure"
  type        = string
  default     = "rg-devsecops-tfstate-ci"
}

variable "storage_account_name" {
  description = "Globally unique Terraform state storage account name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must contain 3 to 24 lowercase letters or numbers."
  }
}

variable "state_containers" {
  description = "Separate Terraform state containers"
  type        = set(string)
  default     = ["bootstrap", "dev", "prod"]
}

variable "monthly_budget" {
  description = "Monthly budget in the Azure subscription billing currency"
  type        = number

  validation {
    condition     = var.monthly_budget > 0
    error_message = "Monthly budget must be greater than zero."
  }
}

variable "budget_alert_emails" {
  description = "Email addresses for Azure budget notifications"
  type        = list(string)
  sensitive   = true

  validation {
    condition     = length(var.budget_alert_emails) > 0
    error_message = "At least one budget alert email is required."
  }
}

variable "tags" {
  description = "Common tags for bootstrap resources"
  type        = map(string)

  default = {
    Project     = "Enterprise-DevSecOps"
    Environment = "Shared"
    ManagedBy   = "Terraform"
    Purpose     = "Platform-Foundation"
  }
}

variable "budget_start_date" {
  description = "Budget start date in RFC3339 format"
  type        = string
}

variable "bootstrap_admin_object_id" {
  description = "Microsoft Entra object ID of the bootstrap administrator"
  type        = string
}
