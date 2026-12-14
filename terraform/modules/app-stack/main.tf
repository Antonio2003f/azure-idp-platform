resource "azurerm_service_plan" "this" {
  name                = "asp-idp-${var.environment_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.sku_name
  tags                = var.tags

}
resource "azurerm_linux_web_app" "this" {
  name                      = "app-idp-${var.environment_name}"
  location                  = var.location
  resource_group_name       = var.resource_group_name
  service_plan_id           = azurerm_service_plan.this.id
  https_only                = true
  virtual_network_subnet_id = var.subnet_id
  tags                      = var.tags

  site_config {
    always_on           = var.sku_name != "B1" ? true : false
    minimum_tls_version = "1.2"
    ftps_state          = "Disabled"

    application_stack {
      python_version = "3.12"
    }
  }
  app_settings = {
    "ENVIRONMENT_NAME" = var.environment_name
    "MANAGED_BY"       = "Azure-IDP"
  }
  identity {
    type = "SystemAssigned"
  }
}
