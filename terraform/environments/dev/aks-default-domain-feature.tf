
# ReleaseGuard Dev - AKS managed default domain preview.
# Subscription-level registration required before enabling aksapp.io.

resource "azurerm_resource_provider_feature_registration" "aks_default_domain" {
  name          = "DefaultDomainPreview"
  provider_name = "Microsoft.ContainerService"
}

