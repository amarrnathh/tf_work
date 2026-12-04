resource "azurerm_service_plan" "main" {
  name                = "${var.prefix}-${var.env}-asp"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.sku
  worker_count        = var.worker_count
  tags                = var.tags
}

resource "azurerm_linux_web_app" "main" {
  name                      = "${var.prefix}-${var.env}-app"
  location                  = var.location
  resource_group_name       = var.resource_group_name
  service_plan_id           = azurerm_service_plan.main.id
  https_only                = true
  virtual_network_subnet_id = var.subnet_id
  app_settings              = var.app_settings

  identity {
    type = "SystemAssigned"
  }

  site_config {
    vnet_route_all_enabled = true
    application_stack {
      node_version = "22-lts"
    }
  }

  tags = var.tags
}
