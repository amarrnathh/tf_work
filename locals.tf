data "azurerm_client_config" "current" {}

# Looks up the public IP of the machine running Terraform, so it can reach Key Vault and Storage.
data "http" "current_ip" {
  count = var.allow_current_ip ? 1 : 0

  url = var.current_ip_lookup_url

  lifecycle {
    postcondition {
      condition     = self.status_code == 200 && can(regex("^(\\d{1,3}\\.){3}\\d{1,3}$", trimspace(self.response_body)))
      error_message = "Could not get this machine's public IPv4 address from ${var.current_ip_lookup_url}. Set allow_current_ip = false to skip."
    }
  }
}

locals {
  region_short_names = {
    southindia   = "ins"
    centralindia = "inc"
    westindia    = "inw"
    eastus       = "eus"
    eastus2      = "eus2"
    westeurope   = "weu"
    northeurope  = "neu"
  }
  region_short = lookup(local.region_short_names, var.location, var.location)

  name_prefix = "${var.project}-${var.environment}-${local.region_short}"

  # Key Vault, Storage and web app names must be unique across all of Azure.
  # This suffix is built from the subscription, project and environment, so it is the same
  # on every run (unlike a random string) but different in another subscription.
  unique_suffix = substr(sha1("${data.azurerm_client_config.current.subscription_id}-${var.project}-${var.environment}"), 0, 6)

  names = {
    resource_group   = "rg-${local.name_prefix}"
    virtual_network  = "vnet-${local.name_prefix}"
    app_subnet       = "snet-app-${local.name_prefix}"
    endpoint_subnet  = "snet-pe-${local.name_prefix}"
    key_vault        = "kv-${var.project}-${var.environment}-${local.unique_suffix}"
    app_service_plan = "asp-${local.name_prefix}"
    web_app          = "app-${local.name_prefix}-${local.unique_suffix}"
    web_app_identity = "id-app-${local.name_prefix}"
    storage_account  = "st${var.project}${var.environment}${local.unique_suffix}"
  }

  tags = merge(var.tags, {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  })

  machine_ip_addresses = var.allow_current_ip ? [trimspace(data.http.current_ip[0].response_body)] : []

  database_secret_name = "database-connection-string"

  # Keys here must match the private endpoint keys below.
  private_dns_zones = {
    key_vault    = "privatelink.vaultcore.azure.net"
    storage_blob = "privatelink.blob.core.windows.net"
    storage_web  = "privatelink.web.core.windows.net"
    web_app      = "privatelink.azurewebsites.net"
  }

  # Key Vault and Storage endpoints. The web app endpoint is created separately in main.tf.
  # The web endpoint is only needed when the static website is on.
  private_endpoints = merge(
    {
      key_vault = {
        target_resource_id = module.key_vault.id
        subresource_name   = "vault"
      }
      storage_blob = {
        target_resource_id = module.storage_account.id
        subresource_name   = "blob"
      }
    },
    !var.storage_static_website.enabled ? {} : {
      storage_web = {
        target_resource_id = module.storage_account.id
        subresource_name   = "web"
      }
    },
  )

  # One entry per container and role, for example "logs-Storage Blob Delegator".
  web_app_container_roles = merge([
    for container, roles in var.storage_containers : {
      for role in roles : "${container}-${role}" => { container = container, role = role }
    }
  ]...)
}
