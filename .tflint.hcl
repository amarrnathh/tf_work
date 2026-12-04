config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "all"
}

plugin "azurerm" {
  enabled = true
  version = "0.33.0"
  source  = "github.com/terraform-linters/tflint-ruleset-azurerm"
}

# prevent_destroy cannot be set from a variable, so it would block dev destroys too.
# Data is protected instead by Key Vault soft delete and purge protection (prod),
# and Storage soft delete and versioning.
rule "azurerm_resources_missing_prevent_destroy" {
  enabled = false
}

# Prod uses a health check path instead, which removes unhealthy instances.
rule "azurerm_app_service_missing_auto_heal_setting" {
  enabled = false
}
