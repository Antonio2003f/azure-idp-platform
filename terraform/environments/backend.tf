terraform {
  backend "azurerm" {
    key              = "idp-environments.tfstate"
    use_oidc         = true
    use_azuread_auth = true
  }
}
