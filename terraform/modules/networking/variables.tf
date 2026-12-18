
variable "resource_group_name" {
  description = "Resource group containing network resources"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
}

variable "vnet_cidr" {
  description = "Virtual network address range"
  type        = string
}

variable "aks_subnet_name" {
  description = "AKS node subnet name"
  type        = string
}

variable "aks_subnet_cidr" {
  description = "AKS node subnet CIDR"
  type        = string
}

variable "aks_nsg_name" {
  description = "AKS subnet NSG name"
  type        = string
}

variable "tags" {
  description = "Common Azure resource tags"
  type        = map(string)
  default     = {}
}

# PostgreSQL Flexible Server private networking

variable "postgres_subnet_name" {
  description = "Dedicated PostgreSQL Flexible Server subnet name"
  type        = string
}

variable "postgres_subnet_cidr" {
  description = "Dedicated PostgreSQL Flexible Server subnet CIDR"
  type        = string
}
