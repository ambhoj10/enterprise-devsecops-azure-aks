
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
variable "aks_platform_cd_principal_object_id" {
  description = "Microsoft Entra object ID of the Azure DevOps AKS platform CD service principal"
  type        = string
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
