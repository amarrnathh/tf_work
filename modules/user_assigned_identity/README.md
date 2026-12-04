# User-assigned managed identity module

Creates a managed identity that exists on its own, separate from any app. Because it exists
before the app, its role assignments can be in place before the app first starts.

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
| [azurerm_user_assigned_identity.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the managed identity. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the managed identity. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to create the managed identity in. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to add to the managed identity. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_client_id"></a> [client\_id](#output\_client\_id) | Client ID of the managed identity. Apps pass this to Azure SDKs to pick this identity. |
| <a name="output_id"></a> [id](#output\_id) | Resource ID of the managed identity. Attach it to resources with this. |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | Object ID of the managed identity. Use it in role assignments. |
<!-- END_TF_DOCS -->
