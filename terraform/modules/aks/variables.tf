variable "name" {
  description = "AKS cluster name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing AKS"
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for the cluster"
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string
}

variable "aks_subnet_id" {
  description = "Existing subnet ID for AKS nodes"
  type        = string
}

variable "kubernetes_version" {
  description = "AKS Kubernetes version"
  type        = string
  default     = "1.36.6"
}

variable "node_vm_size" {
  description = "VM size for the system node pool"
  type        = string
  default     = "Standard_D4s_v3"
}

variable "authorized_ip_ranges" {
  description = "Approved public IPv4 CIDRs allowed to access the AKS API"
  type        = list(string)

  validation {
    condition = (
      length(var.authorized_ip_ranges) > 0 &&
      alltrue([
        for cidr in var.authorized_ip_ranges :
        can(cidrnetmask(cidr)) && cidr != "0.0.0.0/0"
      ])
    )

    error_message = "Provide at least one approved IPv4 CIDR; unrestricted 0.0.0.0/0 is forbidden."
  }
}

variable "tags" {
  description = "Common Azure resource tags"
  type        = map(string)
  default     = {}
}
variable "aks_identity_id" {
  description = "Resource ID of the AKS control-plane user-assigned managed identity"
  type        = string
}
variable "enable_key_vault_csi" {
  description = "Enable Azure Key Vault Secrets Store CSI Driver"
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for AKS Container Insights"
  type        = string
  default     = null
}
