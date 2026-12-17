
variable "name" {
  description = "Azure Container Registry name"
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

variable "tags" {
  description = "Common Azure tags"
  type        = map(string)
  default     = {}
}

