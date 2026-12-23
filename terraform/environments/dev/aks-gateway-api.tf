
# AKS lifecycle remains managed by AzureRM.
# AzAPI manages Gateway API and Application Routing configuration.
# Enable AKS managed default domain for HTTPS.
# Keep NGINX disabled and Istio Gateway API enabled.

resource "azapi_update_resource" "aks_gateway_api" {
  resource_id = module.aks.id
  type        = "Microsoft.ContainerService/managedClusters@2026-03-02-preview"

  body = {
    properties = {
      ingressProfile = {
        gatewayAPI = {
          installation = "Standard"
        }

        webAppRouting = {
          enabled = true

          defaultDomain = {
            enabled = true
          }

          nginx = {
            defaultIngressControllerType = "None"
          }

          gatewayAPIImplementations = {
            appRoutingIstio = {
              mode = "Enabled"
            }
          }
        }
      }
    }
  }

  response_export_values = [
    "properties.ingressProfile"
  ]

  depends_on = [
    module.aks,
    azurerm_resource_provider_feature_registration.aks_default_domain
  ]
}

