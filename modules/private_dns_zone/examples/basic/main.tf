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
  name     = "rg-example-dns"
  location = "southindia"
}

resource "azurerm_virtual_network" "example" {
  name                = "vnet-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.10.0.0/24"]
}

module "private_dns_zone" {
  source = "../.."

  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.example.name
  virtual_network_ids = { vnet-example = azurerm_virtual_network.example.id }
}
