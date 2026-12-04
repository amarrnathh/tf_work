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
  name     = "rg-example-web"
  location = "southindia"
}

# Run this from inside a VNet that can reach the account, because public access is turned off.
module "storage_account" {
  source = "../../../storage_account"

  name                = "stexampleweb001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
}

module "storage_static_website" {
  source = "../.."

  storage_account_id = module.storage_account.id
}
