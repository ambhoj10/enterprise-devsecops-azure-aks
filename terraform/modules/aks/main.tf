
resource "azurerm_kubernetes_cluster" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix

  kubernetes_version = var.kubernetes_version

  sku_tier     = "Free"
  support_plan = "KubernetesOfficial"

  # Enable Azure Policy for Kubernetes governance
  azure_policy_enabled = true

  # Secure authentication and workload identity
  role_based_access_control_enabled = true
  local_account_disabled            = true
  oidc_issuer_enabled               = true
  workload_identity_enabled         = true

  azure_active_directory_role_based_access_control {
    tenant_id          = var.tenant_id
    azure_rbac_enabled = true
  }

  # Dev uses a public API endpoint with explicitly
  # approved client IP ranges.
  private_cluster_enabled = false

  api_server_access_profile {
    authorized_ip_ranges = var.authorized_ip_ranges
  }

  default_node_pool {
    name                        = "system"
    vm_size                     = var.node_vm_size
    node_count                  = 1
    auto_scaling_enabled        = false
    vnet_subnet_id              = var.aks_subnet_id
    temporary_name_for_rotation = "systemtemp"
    os_disk_size_gb             = 64
    node_public_ip_enabled      = false

    # Match existing AKS node pool upgrade settings.
    # Prevent unintended node pool changes.
    upgrade_settings {
      max_surge                     = "10%"
      drain_timeout_in_minutes      = 0
      node_soak_duration_in_minutes = 0
    }

    tags = var.tags
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    network_policy      = "cilium"

    pod_cidr       = "10.100.0.0/16"
    service_cidr   = "10.200.0.0/16"
    dns_service_ip = "10.200.0.10"

    load_balancer_sku = "standard"
    outbound_type     = "loadBalancer"
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [var.aks_identity_id]
  }

  # Use manually managed AKS node pools
  node_provisioning_profile {
    mode = "Manual"
  }

  # Azure Key Vault Secrets Store CSI Driver.
  # Optional for reusable AKS module.
  # Enables automatic rotation of synchronized secrets.
  dynamic "key_vault_secrets_provider" {
    for_each = var.enable_key_vault_csi ? [1] : []

    content {
      secret_rotation_enabled  = true
      secret_rotation_interval = "2m"
    }
  }

  # Enable AKS Container Insights using the existing
  # Log Analytics Workspace and managed identity.
  dynamic "oms_agent" {
    for_each = var.log_analytics_workspace_id != null ? [1] : []

    content {
      log_analytics_workspace_id      = var.log_analytics_workspace_id
      msi_auth_for_monitoring_enabled = true
    }
  }

  # Gateway API and Application Routing are managed by AzAPI.
  # Prevent AzureRM from reverting these settings during AKS updates.
  lifecycle {
    ignore_changes = [
      web_app_routing
    ]
  }

  tags = var.tags
}

