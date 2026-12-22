
variable "name" {
  description = "Azure Key Vault name"
  type        = string
}

variable "resource_group_name" {
  description = "Azure resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string
}

variable "allowed_ip_ranges" {
  description = "Public IP ranges allowed to access Azure Key Vault"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common Azure tags"
  type        = map(string)
  default     = {}
}

