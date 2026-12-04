terraform {
  # 1.11+ is needed for write-only arguments, which keep the secret out of the state file.
  required_version = ">= 1.11.0"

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
