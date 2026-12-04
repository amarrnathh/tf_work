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

module "resource_group" {
  source = "../.."

  name     = "rg-example-dev-ins"
  location = "southindia"
  tags     = { environment = "dev" }
}
