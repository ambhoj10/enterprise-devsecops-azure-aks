
# Current Microsoft Entra tenant information
data "azurerm_client_config" "current" {}

# Development resource group
resource "azurerm_resource_group" "dev" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Development networking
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

# Azure Container Registry
module "acr" {
  source = "../../modules/acr"

  name                = "acrdevsecopsdevci"
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location

  tags = var.tags
}

# Azure Key Vault
module "keyvault" {
  source = "../../modules/keyvault"

  name                = "kv-devsecops-dev-ci"
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location
  tenant_id           = data.azurerm_client_config.current.tenant_id

  tags = var.tags
}

