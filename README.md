# tf_work

Terraform for a private web app platform on Azure (South India), with dev and prod environments.

It creates a resource group, a VNet with two subnets, a Key Vault with a database connection
string, a Linux web app that reads that secret, and a storage account with a static website plus
assets and logs containers. Key Vault, Storage and the web app are reached through private
endpoints.

## Directory structure

```
tf_work/
├── main.tf, locals.tf, variables.tf, outputs.tf, versions.tf   shared platform code and defaults
├── environments/
│   ├── dev/    dev.tfvars, README.md, and the files that call the platform
│   └── prod/   prod.tfvars, README.md, and the files that call the platform
├── modules/    one module per resource type, each with a README and examples/basic
└── .gitignore, .tflint.hcl, .terraform-docs.yml
```

## How to run

Run Terraform from `environments/dev` or `environments/prod`. Each folder has its own state and
plan. See the README in each folder for the exact steps.

## Key decisions

| Decision | Why |
| -------- | --- |
| One folder per environment, calling shared code | Separate state per environment, same code everywhere. |
| Defaults in the root `variables.tf` | tfvars files only hold required values and what differs per environment. |
| Private endpoints, plus the machine's IP | The IP running Terraform (from `https://ipinfo.io/ip`) is the only firewall exception, so Terraform can write secrets and storage settings. Set `allow_current_ip = false` to go fully private. |
| Secret written with `value_wo` from an ephemeral variable | The connection string is never saved in state or plan files. |
| User-assigned identity for the web app | Its Key Vault and Storage roles exist before the app starts. |
| Storage keys and SAS turned off | Only Microsoft Entra ID logins work. |
| `time_sleep` after role assignments | New roles take a few minutes to start working, which avoids a 403 on first apply. |
| Purge protection off by default, on in prod | Dev can be rebuilt with the same names; prod cannot be deleted by mistake. |

## Why `for_each` for the containers, not `count`

`count` tracks items by position, `for_each` by name. With `count`, removing `assets` from
`["assets", "logs"]` shifts `logs` to position 0, so Terraform deletes and recreates it along with
its files. With `for_each`, only `assets` is removed.

## Repository config files

| File | Why |
| ---- | --- |
| `.gitignore` | Keeps state, plans, `.terraform/` and secret tfvars out of git. The environment lock files are committed so every machine uses the same provider versions. |
| `.tflint.hcl` | Lints all code with the core and azurerm rulesets. |
| `.terraform-docs.yml` | Generates the Inputs and Outputs tables in each module README. |

## Lint and docs

```bash
terraform fmt -recursive
tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"
for m in modules/*/; do terraform-docs -c .terraform-docs.yml "$m"; done
```
