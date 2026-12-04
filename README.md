
## Folder structure
Created a module directory so to keep all the modules for each resource and root module have main.tf where all these modules are called 

under modules/ (each module has main.tf, variables.tf, outputs.tf, versions.tf) \
-> vnet/                -  VNet Resource\
-> keyvault/            -  Key Vault Resource\
-> storage/             -  storage account and containers Resource\
-> webapp/              -  app service plan and web app Resource\
Under current/root directory - \
-> main.tf              -  resource group, subnet, secret, role assignments, calls the modules \
-> variables.tf         -  root inputs, values come from the tfvars file \
-> outputs.tf           -  web app default hostname and storage account name \
-> versions.tf          -  terraform and provider versions, backend \
-> dev.tfvars           -  dev environment values \
-> prod.tfvars          -  prod environment values \
-> dev.backend.tfvars   -  dev state location, used at init \
-> prod.backend.tfvars  -  prod state location, used at init

### Why I organized it this way

- vnet, key vault, storage, web app is its own module.
- The root main.tf calls the same modules for dev and prod.
- Dev values are in dev.tfvars and prod values are in prod.tfvars.
- Resource names are built from the project and environment, like task-dev-rg.

## Commands to run

```bash
# for dev
export TF_VAR_database_connection_string='something'
terraform init -reconfigure -backend-config=dev.backend.tfvars
terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars

# for prod
export TF_VAR_database_connection_string='something'
terraform init -reconfigure -backend-config=prod.backend.tfvars
terraform plan -var-file=prod.tfvars
terraform apply -var-file=prod.tfvars
```


## for_each vs count

I used for_each for the storage containers, so I write
the block once instead of copying it for each item.

for_each keeps track of each item by its name. If I remove one container, only that one is
deleted. count keeps track by position (0, 1, 2). If I remove the first item, the others move
up one place, and Terraform deletes and recreates them.


## Assumptions and trade-offs

- No private endpoints. I am assuming  not needed for this task.
- My public IP is allowed on Key Vault and Storage so Terraform can deploy them.
- Assumed p project name is task, so names look like task-dev-rg.
- created separate module for each resource like webapp , vnet, storage account and keyvault
- Assuming dev and prod share one state storage account and use different file names inside it