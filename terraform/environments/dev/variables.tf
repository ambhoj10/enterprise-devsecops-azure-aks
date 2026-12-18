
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
variable "aks_authorized_ip_ranges" {
  description = "Approved public IPv4 CIDRs for AKS API access"
  type        = list(string)

  validation {
    condition = (
      length(var.aks_authorized_ip_ranges) > 0 &&
      alltrue([
        for cidr in var.aks_authorized_ip_ranges :
        can(cidrnetmask(cidr)) && cidr != "0.0.0.0/0"
      ])
    )

    error_message = "Provide approved IP ranges. Unrestricted API access is not allowed."
  }
}
# PostgreSQL Flexible Server configuration

variable "postgres_server_name" {
  description = "Globally unique PostgreSQL Flexible Server name"
  type        = string
}

variable "postgres_admin_group_object_id" {
  description = "Microsoft Entra Object ID of the PostgreSQL administrator group"
  type        = string
}
