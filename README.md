# tf_work

Terraform for a private web app platform on Azure (South India), with separate dev and prod
environments.

It creates a resource group, a VNet with two subnets, a Key Vault holding a dummy database
connection string, a Linux web app that reads that secret, and a storage account with a static
website plus `assets` and `logs` containers. Everything is reached through private endpoints.
The only public exception is the public IP of the machine running Terraform, which is allowed
through the Key Vault and Storage firewalls so it can create secrets and storage settings.

## Architecture

```
 VNet 10.10.0.0/24 (dev) / 10.20.0.0/24 (prod)
 ├── snet-app /26   web app outbound traffic (VNet integration, delegated to App Service)
 └── snet-pe  /27   private endpoints: Key Vault, Storage blob, Storage web, web app
 Private DNS zones linked to the VNet resolve service names to those private IPs.

 Web app identity (user-assigned) ── Key Vault Secrets User ─────────> Key Vault
                                  ── Storage Blob Data Reader ───────> assets
                                  ── Storage Blob Data Contributor ──> logs
```

## Directory structure

```
tf_work/
├── main.tf, locals.tf, variables.tf, outputs.tf, versions.tf
│                                                the platform, used as a module by each environment
├── environments/                                run Terraform from these folders
│   ├── dev/
│   │   ├── main.tf                              calls the platform (source = "../..")
│   │   ├── dev.tfvars                           only what dev must set or changes
│   │   ├── README.md                            how to run dev
│   │   ├── variables.tf, outputs.tf             inputs from tfvars, outputs passed back up
│   │   ├── providers.tf, versions.tf            Azure login settings and provider versions
│   │   └── .terraform.lock.hcl                  pins provider versions (commit it)
│   └── prod/                                    same files, with prod.tfvars
├── modules/                                     one module per resource type
│   ├── resource_group, virtual_network, subnet, private_dns_zone, private_endpoint
│   ├── key_vault, user_assigned_identity
│   ├── app_service_plan, linux_web_app
│   └── storage_account, storage_static_website
│       each has main.tf, variables.tf, outputs.tf, versions.tf, README.md, examples/basic/
└── .gitignore, .terraformignore, .tflint.hcl, .terraform-docs.yml
```

Each environment folder holds only its values and its provider settings. Both call the same
platform code at the repo root, so dev and prod can never drift apart in what they build.

## Key decisions

| Decision | Why |
| -------- | --- |
| One module per resource type | Small, readable, reusable pieces. The root wires them together. |
| One folder per environment, calling the shared platform code | Each folder has its own tfvars, state file and plan, so a dev run can never touch prod state. Both folders call the same code at the repo root. |
| Provider settings in each environment folder | Each environment can log in to a different subscription or identity without changing the shared code. |
| Defaults live once, in the root `variables.tf` | Defaults suit dev. The tfvars files only hold required values and what differs, so prod's file shows exactly how prod differs. Optional root inputs use `nullable = false`, so a value left unset in an environment (null) falls back to the root default. |
| Input validation only in the shared platform code | The environment `variables.tf` files only pass values through, so each rule is written once. |
| Real connection strings passed from the shell, not tfvars | `TF_VAR_database_connection_string` keeps a real secret out of git. dev.tfvars has a dummy value only, so dev runs as-is. The value is never in state or plan files either way. |
| Private endpoints, plus the machine's IP only | Apps reach Key Vault and Storage privately. The Terraform machine's public IP is looked up from `https://ipinfo.io/ip` on every run and added as the only firewall exception, so writes that go straight to Key Vault and Storage work without a VNet build agent. Set `allow_current_ip = false` to go fully private. The web app has no public access at all. |
| `vnet_route_all_enabled` on the web app | Sends Key Vault lookups through the VNet to the private endpoint. |
| Key Vault uses RBAC | Access is reviewed like any other Azure role. |
| Secret created directly in the root, not in a module | It is one resource, so a wrapper module adds nothing. Keeping it out of the key_vault module means the vault and its secrets change separately. |
| Secret written with `value_wo` from an ephemeral variable | The value never lands in state or plan files. |
| Key Vault reference without a version | The app picks up a new secret version without a redeploy. |
| User-assigned identity for the web app | Its roles exist before the app starts, so the Key Vault reference works first time. A failed reference can take up to 24 hours to retry. |
| Storage keys, SAS and local users off | Only Microsoft Entra ID logins work. |
| Per-container roles for the web app | Read on `assets`, write on `logs`, nothing else. |
| `time_sleep` after role assignments | New roles take a few minutes to start working. This avoids a 403 on the first apply. |
| Purge protection off by default, on in prod | Prod cannot be permanently deleted by mistake (set in `prod.tfvars`, with 90-day retention). Dev uses the defaults (off, 7 days), so it can be rebuilt with the same names. |
| /24 VNet per environment, different ranges | Enough room for both subnets and growth, and dev and prod can be peered without overlap. |
| No zone redundancy | South India has no availability zones. Prod uses GRS storage and 2 instances instead. |

## Why `for_each` for the containers, not `count`

`count` tracks items by position (`[0]`, `[1]`). `for_each` tracks them by name (`["assets"]`).

With `count` and the list `["assets", "logs", "backups"]`, removing `assets` shifts `logs` to
`[0]` and `backups` to `[1]`. Terraform then deletes and recreates both containers, along with
their files. With `for_each`, only `assets` is removed and the others are untouched. Each
container can also carry its own settings, such as the web app's role.

`count` is used only for the static website, which is a single on/off switch
(`storage_static_website = { enabled = false }` turns it off).

## How to run

Nothing has been applied yet.

### Before you start

- Terraform 1.11+ and the Azure CLI.
- An identity with **Contributor** and **Role Based Access Control Administrator** on the subscription.
- **Network access.** With `allow_current_ip = true` (set in both tfvars files), your machine's public IP is fetched from `https://ipinfo.io/ip`
  and allowed through the Key Vault and Storage firewalls, so you can run from a laptop. The IP is
  checked again on every run: if it changes, the next plan swaps the old IP for the new one.
- **Fully private option.** Set `allow_current_ip = false`. Then run from a build agent in a
  VNet peered to this one and add that VNet to `dns_zone_extra_virtual_network_ids`.

### Values to pass

Each `environments/<env>/<env>.tfvars` holds the required values (`project`, `environment`,
`allow_current_ip` and the three IP ranges) plus anything that differs from the defaults. Prod overrides the App
Service size and instance count, health check path, Key Vault purge protection and retention, and
storage replication and retention. Everything else comes from the defaults in the root
`variables.tf`. The items below are not in the tfvars files:

| Value | How to pass | Notes |
| ----- | ----------- | ----- |
| Subscription | `export ARM_SUBSCRIPTION_ID=<id>` | Or set `subscription_id`. |
| Database connection string | `export TF_VAR_database_connection_string='...'` | Required for prod. dev.tfvars has a dummy value, so remove that line to use a real one (the tfvars value overrides the environment variable). Must be set for both plan and apply. |
| Machine IP | `allow_current_ip` in the tfvars file (required, set to `true` in both) | When `true`, the IP is fetched from `current_ip_lookup_url` (`https://ipinfo.io/ip`). Set `false` for private endpoint only. |
| Build agent VNet | `-var 'dns_zone_extra_virtual_network_ids={agent="<vnet-id>"}'` | Only for the fully private option. |
| Managed identity login | `export TF_VAR_use_managed_identity=true` | On a build agent VM. Add `TF_VAR_managed_identity_client_id` for a user-assigned identity. |

To override a default, add the value to that environment's tfvars file. To change it for every
environment, change the default in the root `variables.tf`. All inputs and defaults are listed in
the generated table at the end of this file. To add a new input, add it to the root
`variables.tf`, then to `variables.tf` (with `default = null`) and `main.tf` in both environment folders.

### Deploy

Run Terraform from the environment's folder. Each folder has its own state file and its own plan.
The full steps, including how to pass the connection string, are in
[environments/dev/README.md](environments/dev/README.md) and
[environments/prod/README.md](environments/prod/README.md).

```bash
# dev
cd environments/dev
export TF_VAR_database_connection_string='Server=tcp:...;Password=...;'
terraform init
terraform plan  -var-file=dev.tfvars -out=dev.tfplan
terraform apply -var-file=dev.tfvars dev.tfplan

# prod
cd environments/prod
export TF_VAR_database_connection_string='Server=tcp:...;Password=...;'
terraform init
terraform plan  -var-file=prod.tfvars -out=prod.tfplan
terraform apply -var-file=prod.tfvars prod.tfplan
```

State is written to `environments/dev/terraform.tfstate` and `environments/prod/terraform.tfstate`.
`-var-file` is repeated at apply, and the connection string must still be set, because ephemeral
values are not stored in the plan.

### Rotate the secret

Set the new `TF_VAR_database_connection_string`, add `database_connection_string_version` to the
tfvars file with a value one higher than before (the default is 1), then plan and apply.

### Destroy

```bash
cd environments/dev
terraform destroy -var-file=dev.tfvars
```

Key Vault is soft-deleted, so its name stays reserved for the retention period (7 days dev, 90 prod).

## Repository config files

| File | Why it is there |
| ---- | --------------- |
| `.gitignore` | Keeps state, plans, `.terraform/`, plugin caches, local overrides and secret tfvars out of git. The `.terraform.lock.hcl` in each environment folder is committed on purpose so every machine uses the same provider build. Lock files created when linting the repo root or the module examples are ignored. |
| `.terraformignore` | Same idea for remote runs (HCP Terraform / Terraform Enterprise): state, plans, secret tfvars and module examples are not uploaded. Without it, only `.git/` and `.terraform/` are skipped. |
| `.tflint.hcl` | Lints the environment folders, the shared platform code and the local modules with the core and azurerm rulesets (azurerm pinned). Two rules are off: `prevent_destroy` cannot be set from a variable and would block dev destroys, and auto-heal is replaced by a health check in prod. |
| `.terraform-docs.yml` | One shared config so every README gets the same generated Inputs and Outputs tables, injected between the doc markers without touching the hand-written text. |

## Lint and docs

```bash
terraform fmt -recursive
terraform -chdir=environments/dev init && terraform -chdir=environments/dev validate
terraform -chdir=environments/prod init && terraform -chdir=environments/prod validate
tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"
for m in modules/*/; do terraform-docs -c .terraform-docs.yml "$m"; done
terraform-docs -c .terraform-docs.yml .
```

## Known limitations

- **Machine IP is left open after apply.** The firewall exception stays until the next run.
  For prod, set `allow_current_ip = false` in `prod.tfvars` and apply again after deploying, or use the fully
  private option. Behind a proxy or VPN, the looked-up IP is the exit IP, which may be shared.
- **Local state.** Move to an Azure Storage backend with locking before a team uses this. Only a
  `backend "azurerm"` block in each environment's `versions.tf` needs to be added.
- **Code deployment** also has to come from inside the network, because the web app's deploy
  site is private.
- **Outbound traffic** from the web app uses default outbound access. Add a NAT gateway or
  firewall if you need control or a fixed IP.
- **No diagnostic settings** or Log Analytics yet. Add them before prod use.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.16 |
| <a name="requirement_http"></a> [http](#requirement\_http) | ~> 3.4 |
| <a name="requirement_time"></a> [time](#requirement\_time) | ~> 0.13 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 5.16 |
| <a name="provider_http"></a> [http](#provider\_http) | ~> 3.4 |
| <a name="provider_time"></a> [time](#provider\_time) | ~> 0.13 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_app_service_plan"></a> [app\_service\_plan](#module\_app\_service\_plan) | ./modules/app_service_plan | n/a |
| <a name="module_app_subnet"></a> [app\_subnet](#module\_app\_subnet) | ./modules/subnet | n/a |
| <a name="module_endpoint_subnet"></a> [endpoint\_subnet](#module\_endpoint\_subnet) | ./modules/subnet | n/a |
| <a name="module_key_vault"></a> [key\_vault](#module\_key\_vault) | ./modules/key_vault | n/a |
| <a name="module_linux_web_app"></a> [linux\_web\_app](#module\_linux\_web\_app) | ./modules/linux_web_app | n/a |
| <a name="module_private_dns_zone"></a> [private\_dns\_zone](#module\_private\_dns\_zone) | ./modules/private_dns_zone | n/a |
| <a name="module_private_endpoint"></a> [private\_endpoint](#module\_private\_endpoint) | ./modules/private_endpoint | n/a |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | ./modules/resource_group | n/a |
| <a name="module_storage_account"></a> [storage\_account](#module\_storage\_account) | ./modules/storage_account | n/a |
| <a name="module_storage_static_website"></a> [storage\_static\_website](#module\_storage\_static\_website) | ./modules/storage_static_website | n/a |
| <a name="module_virtual_network"></a> [virtual\_network](#module\_virtual\_network) | ./modules/virtual_network | n/a |
| <a name="module_web_app_identity"></a> [web\_app\_identity](#module\_web\_app\_identity) | ./modules/user_assigned_identity | n/a |
| <a name="module_web_app_private_endpoint"></a> [web\_app\_private\_endpoint](#module\_web\_app\_private\_endpoint) | ./modules/private_endpoint | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_key_vault_secret.database_connection_string](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_secret) | resource |
| [azurerm_role_assignment.web_app_key_vault_secrets_user](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.web_app_storage_container](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [time_sleep.rbac_propagation](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |
| [http_http.current_ip](https://registry.terraform.io/providers/hashicorp/http/latest/docs/data-sources/http) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allow_current_ip"></a> [allow\_current\_ip](#input\_allow\_current\_ip) | Allow the public IP of the machine running Terraform through the Key Vault and Storage firewalls. Set to false to make them private endpoint only. | `bool` | n/a | yes |
| <a name="input_app_subnet_address_prefixes"></a> [app\_subnet\_address\_prefixes](#input\_app\_subnet\_address\_prefixes) | IP range for the web app integration subnet. A /26 or larger is recommended by Microsoft. | `list(string)` | n/a | yes |
| <a name="input_database_connection_string"></a> [database\_connection\_string](#input\_database\_connection\_string) | Database connection string stored in Key Vault. This setup uses a dummy value. Ephemeral, so it is never saved in state or plan files. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name: dev or prod. | `string` | n/a | yes |
| <a name="input_private_endpoint_subnet_address_prefixes"></a> [private\_endpoint\_subnet\_address\_prefixes](#input\_private\_endpoint\_subnet\_address\_prefixes) | IP range for the private endpoint subnet. | `list(string)` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Short project name used in every resource name. 2 to 8 lowercase letters and numbers, because storage account names allow nothing else. | `string` | n/a | yes |
| <a name="input_vnet_address_space"></a> [vnet\_address\_space](#input\_vnet\_address\_space) | IP ranges for the VNet. Use a different range per environment so they can be peered later. | `list(string)` | n/a | yes |
| <a name="input_app_service_plan_sku"></a> [app\_service\_plan\_sku](#input\_app\_service\_plan\_sku) | App Service plan size, for example B1 for dev and P1v3 for prod. | `string` | `"B1"` | no |
| <a name="input_app_service_plan_worker_count"></a> [app\_service\_plan\_worker\_count](#input\_app\_service\_plan\_worker\_count) | Number of App Service plan instances. | `number` | `1` | no |
| <a name="input_app_subnet_default_outbound_access_enabled"></a> [app\_subnet\_default\_outbound\_access\_enabled](#input\_app\_subnet\_default\_outbound\_access\_enabled) | Let the web app reach the internet without a NAT gateway. Needed for things like npm or pip installs during deployment. | `bool` | `true` | no |
| <a name="input_current_ip_lookup_url"></a> [current\_ip\_lookup\_url](#input\_current\_ip\_lookup\_url) | Service that returns this machine's public IPv4 address as plain text. | `string` | `"https://ipinfo.io/ip"` | no |
| <a name="input_database_connection_string_version"></a> [database\_connection\_string\_version](#input\_database\_connection\_string\_version) | Bump this by 1 whenever database\_connection\_string changes, so the new value is written to Key Vault. | `number` | `1` | no |
| <a name="input_dns_zone_extra_virtual_network_ids"></a> [dns\_zone\_extra\_virtual\_network\_ids](#input\_dns\_zone\_extra\_virtual\_network\_ids) | Extra VNets to link to the private DNS zones, for example the VNet your build agent runs in. Key is a label, value is the VNet ID. | `map(string)` | `{}` | no |
| <a name="input_key_vault_purge_protection_enabled"></a> [key\_vault\_purge\_protection\_enabled](#input\_key\_vault\_purge\_protection\_enabled) | Block permanent deletion of the vault during the retention period. Cannot be turned off once on. Off by default so non-prod vaults can be recreated quickly. | `bool` | `false` | no |
| <a name="input_key_vault_sku_name"></a> [key\_vault\_sku\_name](#input\_key\_vault\_sku\_name) | Key Vault pricing tier: standard or premium. | `string` | `"standard"` | no |
| <a name="input_key_vault_soft_delete_retention_days"></a> [key\_vault\_soft\_delete\_retention\_days](#input\_key\_vault\_soft\_delete\_retention\_days) | Days a deleted vault or secret can be recovered. Between 7 and 90. | `number` | `7` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for every resource. | `string` | `"southindia"` | no |
| <a name="input_rbac_propagation_wait"></a> [rbac\_propagation\_wait](#input\_rbac\_propagation\_wait) | How long to wait after creating role assignments before using them. New roles can take a few minutes to start working. | `string` | `"120s"` | no |
| <a name="input_storage_containers"></a> [storage\_containers](#input\_storage\_containers) | Blob containers to create. The key is the container name. web\_app\_role is the storage role the web app gets on that container, or null for none. | <pre>map(object({<br/>    metadata     = optional(map(string), {})<br/>    web_app_role = optional(string)<br/>  }))</pre> | <pre>{<br/>  "assets": {<br/>    "web_app_role": "Storage Blob Data Reader"<br/>  },<br/>  "logs": {<br/>    "web_app_role": "Storage Blob Data Contributor"<br/>  }<br/>}</pre> | no |
| <a name="input_storage_replication_type"></a> [storage\_replication\_type](#input\_storage\_replication\_type) | Storage replication: LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS. | `string` | `"LRS"` | no |
| <a name="input_storage_soft_delete_retention_days"></a> [storage\_soft\_delete\_retention\_days](#input\_storage\_soft\_delete\_retention\_days) | Days deleted files and containers can be recovered. | `number` | `7` | no |
| <a name="input_storage_static_website"></a> [storage\_static\_website](#input\_storage\_static\_website) | Static website settings. Set enabled = false to turn static website hosting off. | <pre>object({<br/>    enabled            = optional(bool, true)<br/>    index_document     = optional(string, "index.html")<br/>    error_404_document = optional(string, "404.html")<br/>  })</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Extra tags for every resource. project, environment and managed\_by are always added. | `map(string)` | `{}` | no |
| <a name="input_web_app_application_stack"></a> [web\_app\_application\_stack](#input\_web\_app\_application\_stack) | Runtime for the web app. Set exactly one of node\_version, python\_version or dotnet\_version. | <pre>object({<br/>    node_version   = optional(string)<br/>    python_version = optional(string)<br/>    dotnet_version = optional(string)<br/>  })</pre> | <pre>{<br/>  "node_version": "22-lts"<br/>}</pre> | no |
| <a name="input_web_app_health_check_path"></a> [web\_app\_health\_check\_path](#input\_web\_app\_health\_check\_path) | Health check path for the web app, for example /health. Null turns it off. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_key_vault_name"></a> [key\_vault\_name](#output\_key\_vault\_name) | Name of the Key Vault. |
| <a name="output_key_vault_uri"></a> [key\_vault\_uri](#output\_key\_vault\_uri) | URI of the Key Vault. Resolves to a private IP from inside the VNet. |
| <a name="output_machine_ip_addresses"></a> [machine\_ip\_addresses](#output\_machine\_ip\_addresses) | Public IPs currently allowed through the Key Vault and Storage firewalls. |
| <a name="output_private_endpoint_ips"></a> [private\_endpoint\_ips](#output\_private\_endpoint\_ips) | Private IP of each private endpoint. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Name of the resource group. |
| <a name="output_storage_account_name"></a> [storage\_account\_name](#output\_storage\_account\_name) | Name of the storage account. |
| <a name="output_storage_container_ids"></a> [storage\_container\_ids](#output\_storage\_container\_ids) | Blob container IDs, keyed by container name. |
| <a name="output_storage_static_website_url"></a> [storage\_static\_website\_url](#output\_storage\_static\_website\_url) | Static website URL, or null when the static website is off. Only reachable from inside the VNet. |
| <a name="output_virtual_network_id"></a> [virtual\_network\_id](#output\_virtual\_network\_id) | ID of the virtual network. |
| <a name="output_web_app_hostname"></a> [web\_app\_hostname](#output\_web\_app\_hostname) | Hostname of the web app. Only reachable from inside the VNet. |
| <a name="output_web_app_identity_client_id"></a> [web\_app\_identity\_client\_id](#output\_web\_app\_identity\_client\_id) | Client ID of the web app's user-assigned managed identity. |
| <a name="output_web_app_identity_principal_id"></a> [web\_app\_identity\_principal\_id](#output\_web\_app\_identity\_principal\_id) | Object ID of the web app's user-assigned managed identity. |
| <a name="output_web_app_name"></a> [web\_app\_name](#output\_web\_app\_name) | Name of the web app. |
<!-- END_TF_DOCS -->
