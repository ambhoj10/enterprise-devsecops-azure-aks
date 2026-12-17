# Allow the AKS kubelet identity to pull container images
# from the development Azure Container Registry.
#
# Role scope: ACR only
# Identity: AKS kubelet managed identity
# Permission: AcrPull (read-only image pull)

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_object_id
  principal_type       = "ServicePrincipal"
}
