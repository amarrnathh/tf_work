resource "azurerm_linux_web_app" "this" {
  name                                           = var.name
  location                                       = var.location
  resource_group_name                            = var.resource_group_name
  service_plan_id                                = var.service_plan_id
  public_network_access_enabled                  = false
  virtual_network_subnet_id                      = var.integration_subnet_id
  https_only                                     = true
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  # The app logs in to Key Vault and Storage with this identity, so no passwords are stored.
  # A user-assigned identity can be given its roles before the app exists.
  identity {
    type         = "UserAssigned"
    identity_ids = [var.user_assigned_identity_id]
  }

  # Key Vault references use the system identity by default. Point them at ours instead.
  key_vault_reference_identity_id = var.user_assigned_identity_id

  site_config {
    always_on           = var.always_on
    ftps_state          = "Disabled"
    http2_enabled       = true
    minimum_tls_version = "1.2"
    health_check_path   = var.health_check_path

    # Send all outbound traffic through the VNet, so Key Vault references use the private endpoint.
    vnet_route_all_enabled = true

    application_stack {
      node_version   = var.application_stack.node_version
      python_version = var.application_stack.python_version
      dotnet_version = var.application_stack.dotnet_version
    }
  }

  app_settings = var.app_settings
  tags         = var.tags
}
