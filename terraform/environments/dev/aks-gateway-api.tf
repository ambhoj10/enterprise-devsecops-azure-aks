
# AKS-managed Gateway API for ReleaseGuard Dev.
# Enables Gateway API and Application Routing operator.
#
# Existing AKS lifecycle remains managed by AzureRM.

resource "azapi_update_resource" "aks_gateway_api" {
  type        = "Microsoft.ContainerService/managedClusters@2026-03-01"
  resource_id = module.aks.id

  body = {
    properties = {
      ingressProfile = {
        gatewayAPI = {
          installation = "Standard"
        }

        webAppRouting = {
          enabled = true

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

  depends_on = [module.aks]
}

