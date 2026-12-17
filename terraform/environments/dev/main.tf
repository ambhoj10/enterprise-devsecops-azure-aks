
# Development environment resource group
resource "azurerm_resource_group" "dev" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Reusable networking module
module "networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location

  vnet_name = "vnet-devsecops-dev-ci"
  vnet_cidr = "10.10.0.0/16"

  aks_subnet_name = "snet-aks-dev-ci"
  aks_subnet_cidr = "10.10.1.0/24"

  aks_nsg_name = "nsg-aks-dev-ci"

  tags = var.tags
}

