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
  name     = "rg-example-id"
  location = "southindia"
}

module "user_assigned_identity" {
  source = "../.."

  name                = "id-app-example-dev-ins"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
}
