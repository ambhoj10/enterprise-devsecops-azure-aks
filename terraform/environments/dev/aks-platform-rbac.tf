# Allow the Azure DevOps platform CD identity
# to install cluster-scoped Kubernetes components.
# Dev lab permission; review during Phase 8.

resource "azurerm_role_assignment" "aks_platform_cd_admin" {
  scope                = module.aks.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"

  principal_id   = var.aks_platform_cd_principal_object_id
  principal_type = "ServicePrincipal"
}
