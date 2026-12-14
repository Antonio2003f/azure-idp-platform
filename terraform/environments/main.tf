locals {
  sku_map = {
    paas = {
      small  = "B1"
      medium = "S1"
    }
    iaas = {
      small  = "Standard_D2als_v6"
      medium = "Standard_D2ads_v5"
    }
  }
  selected_sku = local.sku_map[var.stack_type][var.instance_tier]
  common_tags = {
    Environment  = var.environment_name
    StackType    = var.stack_type
    Requested_By = var.requested_by
    IssuerNumber = var.issue_number
    ManagedBy    = "Terraform-IDP"

  }
}

resource "azurerm_resource_group" "env" {
  name     = "rg-idp-${var.environment_name}"
  location = var.location
  tags     = local.common_tags
}

module "networking" {
  source = "../modules/networking"

  environment_name    = var.environment_name
  location            = azurerm_resource_group.env.location
  resource_group_name = azurerm_resource_group.env.name
  stack_type          = var.stack_type
  tags                = local.common_tags
}
module "app_stack" {
  count  = var.stack_type == "paas" ? 1 : 0
  source = "../modules/app-stack"

  environment_name    = var.environment_name
  location            = azurerm_resource_group.env.location
  resource_group_name = azurerm_resource_group.env.name
  sku_name            = local.selected_sku
  subnet_id           = module.networking.subnet_ids["paas"]
  tags                = local.common_tags
}

module "compute_vm" {
  count  = var.stack_type == "iaas" ? 1 : 0
  source = "../modules/compute-vm"

  environment_name    = var.environment_name
  location            = azurerm_resource_group.env.location
  resource_group_name = azurerm_resource_group.env.name
  vm_size             = local.selected_sku
  subnet_id           = module.networking.subnet_ids["iaas"]
  nsg_id              = module.networking.nsg_id
  tags                = local.common_tags
}
