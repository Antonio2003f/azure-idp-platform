terraform {
  backend "azurerm" {
    key      = "idp-environments.tfstate"
    use_oidc = true

  }
}
