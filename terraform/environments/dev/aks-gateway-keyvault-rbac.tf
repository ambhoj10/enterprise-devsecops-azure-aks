
# ReleaseGuard Dev - Gateway TLS Key Vault access.
# Grant the dedicated TLS identity permission to
# read certificate secrets from Azure Key Vault.

resource "azurerm_role_assignment" "gateway_tls_keyvault_secrets_user" {
  scope                = module.keyvault.id
  role_definition_name = "Key Vault Secrets User"

  principal_id   = azurerm_user_assigned_identity.gateway_tls.principal_id
  principal_type = "ServicePrincipal"
}

