terraform {
  # 1.11+ is needed for write-only arguments, which keep the secret out of the state file.
  required_version = ">= 1.11.0"

  # State is kept in this folder (terraform.tfstate), so dev and prod never share state.

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}
