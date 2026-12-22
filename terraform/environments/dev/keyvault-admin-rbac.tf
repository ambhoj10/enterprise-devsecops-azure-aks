
# ReleaseGuard Dev - Key Vault certificate administration.
# Grant certificate management access to the authorized
# Microsoft Entra ID user without granting secrets access.

resource "azurerm_role_assignment" "keyvault_certificates_officer" {
  scope                = module.keyvault.id
  role_definition_name = "Key Vault Certificates Officer"

  principal_id   = "389848ea-1ad2-48a5-9d86-2f4e0f973fd1"
  principal_type = "User"
}

