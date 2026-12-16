terraform {
  backend "azurerm" {
    resource_group_name  = "rg-devsecops-tfstate-ci"
    storage_account_name = "stdevsecopstfstate1234"
    container_name       = "bootstrap"
    key                  = "bootstrap.tfstate"

    use_azuread_auth = true
  }
}
