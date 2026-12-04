# Passed to terraform init with -backend-config, not -var-file.
# The storage account and container must exist before the first init.
subscription_id      = "00000000-0000-0000-0000-000000000000" # redacted
resource_group_name  = "task-tfstate-rg"
storage_account_name = "tasktfstate"
container_name       = "tfstate"
key                  = "prod.terraform.tfstate"
use_azuread_auth     = true
