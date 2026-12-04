terraform {
  # 1.11+ is needed for value_wo, which keeps the secret out of state.
  required_version = ">= 1.11.0"

  # State is kept in an Azure storage account. The values come from
  # dev.backend.tfvars or prod.backend.tfvars at init.
  backend "azurerm" {}

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }

    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }

    time = {
      source  = "hashicorp/time"
      version = "~> 0.13"
    }
  }
}
