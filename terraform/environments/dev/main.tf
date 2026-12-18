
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

  aks_nsg_name         = "nsg-aks-dev-ci"
  postgres_subnet_name = "snet-postgres-dev-ci"
  postgres_subnet_cidr = "10.10.2.0/24"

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
# Azure Kubernetes Service - Development
module "aks" {
  source = "../../modules/aks"

  name                = "aks-devsecops-dev-ci"
  location            = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name
  dns_prefix          = "aks-devsecops-dev-ci"

  # Kubernetes configuration
  kubernetes_version = "1.36.6"

  # System node pool
  node_vm_size = "Standard_D4s_v3"

  # Reuse existing AKS subnet
  aks_subnet_id = module.networking.aks_subnet_id

  # Microsoft Entra ID
  tenant_id = data.azurerm_client_config.current.tenant_id

  # Restrict Kubernetes API access
  authorized_ip_ranges = var.aks_authorized_ip_ranges

  # Dedicated AKS control-plane managed identity
  aks_identity_id = azurerm_user_assigned_identity.aks_control_plane.id

  # Ensure subnet permissions exist before AKS creation
  depends_on = [
    azurerm_role_assignment.aks_subnet_network_contributor
  ]

  tags = var.tags
}
# ReleaseGuard - Azure Database for PostgreSQL Flexible Server
# Private networking and Microsoft Entra-only authentication

module "postgresql" {
  source = "../../modules/postgresql"

  name                = var.postgres_server_name
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location

  # Dedicated PostgreSQL subnet
  delegated_subnet_id = module.networking.postgres_subnet_id

  # PostgreSQL Private DNS
  private_dns_zone_id = azurerm_private_dns_zone.postgres.id

  # Microsoft Entra authentication
  tenant_id             = data.azurerm_client_config.current.tenant_id
  admin_group_object_id = var.postgres_admin_group_object_id
  admin_group_name      = "sg-releaseguard-db-admins-dev"

  tags = var.tags

  # DNS must be linked before PostgreSQL provisioning
  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.postgres
  ]
}
