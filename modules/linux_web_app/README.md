# Linux web app module

Creates a Linux web app that logs in with a user-assigned managed identity (also used for Key Vault references), VNet integration with all outbound traffic routed through the VNet, public access off, HTTPS only, TLS 1.2 and basic-auth publishing turned off.

## Example

See [examples/basic](./examples/basic/main.tf) for a working sample.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.16, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | >= 5.16, < 6.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_linux_web_app.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_web_app) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_integration_subnet_id"></a> [integration\_subnet\_id](#input\_integration\_subnet\_id) | Subnet for outbound VNet integration. Must be delegated to Microsoft.Web/serverFarms. | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the web app. Must match the App Service plan. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the web app. Must be globally unique because it becomes <name>.azurewebsites.net. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to create the web app in. | `string` | n/a | yes |
| <a name="input_service_plan_id"></a> [service\_plan\_id](#input\_service\_plan\_id) | ID of the Linux App Service plan to run on. | `string` | n/a | yes |
| <a name="input_user_assigned_identity_id"></a> [user\_assigned\_identity\_id](#input\_user\_assigned\_identity\_id) | Resource ID of the user-assigned managed identity the app logs in with. Also used for Key Vault references. | `string` | n/a | yes |
| <a name="input_always_on"></a> [always\_on](#input\_always\_on) | Keep the app loaded even when idle. Avoids slow first requests. | `bool` | `true` | no |
| <a name="input_app_settings"></a> [app\_settings](#input\_app\_settings) | App settings (environment variables). Use @Microsoft.KeyVault(SecretUri=...) values to pull secrets from Key Vault. | `map(string)` | `{}` | no |
| <a name="input_application_stack"></a> [application\_stack](#input\_application\_stack) | Language runtime for the app. Set exactly one of node\_version, python\_version or dotnet\_version. | <pre>object({<br/>    node_version   = optional(string)<br/>    python_version = optional(string)<br/>    dotnet_version = optional(string)<br/>  })</pre> | <pre>{<br/>  "node_version": "22-lts"<br/>}</pre> | no |
| <a name="input_health_check_path"></a> [health\_check\_path](#input\_health\_check\_path) | Path App Service calls to check the app is healthy, for example /health. Leave null to turn off. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to add to the web app. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_default_hostname"></a> [default\_hostname](#output\_default\_hostname) | Hostname of the web app. Resolves to the private endpoint IP from inside the VNet. |
| <a name="output_id"></a> [id](#output\_id) | ID of the web app. |
| <a name="output_name"></a> [name](#output\_name) | Name of the web app. |
<!-- END_TF_DOCS -->
