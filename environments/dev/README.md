# dev environment

Deploys the platform for dev into the subscription set in `dev.tfvars` (`subscription_id`, a
dummy value until you replace it). Values are in `dev.tfvars`. Anything not set there uses the
defaults in the root `variables.tf`.

## Run

```bash
cd environments/dev

az login

terraform init
terraform plan  -var-file=dev.tfvars -out=dev.tfplan
terraform apply -var-file=dev.tfvars dev.tfplan
```

`dev.tfvars` holds a dummy database connection string, so dev runs as-is. For a real value,
delete that line from `dev.tfvars` and export it instead. A value in the tfvars file overrides
the environment variable.

```bash
export TF_VAR_database_connection_string='Server=tcp:...;Database=appdb;User ID=appuser;Password=...;'
```

Keep it set for both plan and apply. It is never saved in the plan or state, so Terraform needs
it again at apply.

## Change the connection string

Update the value (in `dev.tfvars` or the environment variable), add
`database_connection_string_version` to `dev.tfvars` with a number one higher than before (the
default is 1), then plan and apply.

## Destroy

```bash
terraform destroy -var-file=dev.tfvars
```
