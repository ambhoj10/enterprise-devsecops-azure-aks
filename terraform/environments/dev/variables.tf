
variable "location" {
  description = "Azure region for Dev resources"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Dev environment resource group"
  type        = string
  default     = "rg-devsecops-dev-ci"
}

variable "tags" {
  description = "Common Dev resource tags"
  type        = map(string)

  default = {
    Project     = "Enterprise-DevSecOps"
    Environment = "Dev"
    ManagedBy   = "Terraform"
    Purpose     = "Platform-Development"
  }
}

