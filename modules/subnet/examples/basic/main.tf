terraform {
  required_version = ">= 1.11.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}

provider "azurerm" {
  features {}
  storage_use_azuread = true
}

resource "azurerm_resource_group" "example" {
  name     = "rg-example-subnet"
  location = "southindia"
}

resource "azurerm_virtual_network" "example" {
  name                = "vnet-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.10.0.0/24"]
}

# A subnet delegated to App Service, for web app VNet integration.
module "app_subnet" {
  source = "../.."

  name                            = "snet-app-example"
  resource_group_name             = azurerm_resource_group.example.name
  virtual_network_name            = azurerm_virtual_network.example.name
  address_prefixes                = ["10.10.0.0/26"]
  default_outbound_access_enabled = true

  delegation = {
    name         = "app-service"
    service_name = "Microsoft.Web/serverFarms"
    actions      = ["Microsoft.Network/virtualNetworks/subnets/action"]
  }
}

# A plain subnet for private endpoints.
module "endpoint_subnet" {
  source = "../.."

  name                 = "snet-pe-example"
  resource_group_name  = azurerm_resource_group.example.name
  virtual_network_name = azurerm_virtual_network.example.name
  address_prefixes     = ["10.10.0.64/27"]
}
