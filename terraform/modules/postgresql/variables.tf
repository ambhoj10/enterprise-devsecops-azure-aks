# PostgreSQL Flexible Server name
variable "name" {
  description = "Name of the PostgreSQL Flexible Server"
  type        = string
}

# Azure resource group
variable "resource_group_name" {
  description = "Resource group containing PostgreSQL"
  type        = string
}

# Azure region
variable "location" {
  description = "Azure region for PostgreSQL"
  type        = string
}

# Microsoft Entra tenant
variable "tenant_id" {
  description = "Microsoft Entra tenant ID for passwordless authentication"
  type        = string
}

# Dedicated PostgreSQL subnet
variable "delegated_subnet_id" {
  description = "ID of the subnet delegated to PostgreSQL Flexible Server"
  type        = string
}

# PostgreSQL private DNS zone
variable "private_dns_zone_id" {
  description = "ID of the PostgreSQL private DNS zone"
  type        = string
}

# Standard Azure resource tags
variable "tags" {
  description = "Tags applied to PostgreSQL resources"
  type        = map(string)
  default     = {}
}
# PostgreSQL Microsoft Entra administrator group

variable "admin_group_object_id" {
  description = "Object ID of the Microsoft Entra database administrator group"
  type        = string
}

variable "admin_group_name" {
  description = "Display name of the Microsoft Entra database administrator group"
  type        = string
}
