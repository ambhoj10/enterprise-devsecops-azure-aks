
# AKS lifecycle remains managed by AzureRM.
# AzAPI manages Gateway API and Application Routing configuration.
# Disable default NGINX while keeping Istio Gateway API enabled.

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

  depends_on = [module.aks]
}

