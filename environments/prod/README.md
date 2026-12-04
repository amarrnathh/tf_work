# prod environment

Deploys the platform for prod into the subscription set in `prod.tfvars` (`subscription_id`, a
dummy value until you replace it). Values are in `prod.tfvars`. Anything not set there uses the
defaults in the root `variables.tf`.

Prod differs from the defaults: P1v3 plan with 2 instances, a `/health` check, GRS storage, and
Key Vault purge protection on (a destroyed vault stays reserved for 90 days).

## Run

```bash
cd environments/prod

az login

# The connection string is not in prod.tfvars, so pass it from the shell.
export TF_VAR_database_connection_string='Server=tcp:...;Database=appdb;User ID=appuser;Password=...;'

terraform init
terraform plan  -var-file=prod.tfvars -out=prod.tfplan
terraform apply -var-file=prod.tfvars prod.tfplan
```

Keep `TF_VAR_database_connection_string` set for both plan and apply. It is never saved in the
plan or state, so Terraform needs it again at apply.

## Change the connection string

Export the new value, add `database_connection_string_version` to `prod.tfvars` with a number one
higher than before (the default is 1), then plan and apply.

## Destroy

```bash
terraform destroy -var-file=prod.tfvars
```
