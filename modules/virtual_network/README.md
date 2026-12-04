# Virtual network module

Creates the VNet that the web app, Key Vault and Storage communicate over. Subnets are created separately with the subnet module.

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
| [azurerm_virtual_network.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_address_space"></a> [address\_space](#input\_address\_space) | IP ranges for the virtual network, for example ["10.10.0.0/24"]. | `list(string)` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the virtual network. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the virtual network. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to create the virtual network in. | `string` | n/a | yes |
| <a name="input_dns_servers"></a> [dns\_servers](#input\_dns\_servers) | Custom DNS servers. Leave empty to use Azure DNS. | `list(string)` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to add to the virtual network. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_address_space"></a> [address\_space](#output\_address\_space) | IP ranges of the virtual network. |
| <a name="output_id"></a> [id](#output\_id) | ID of the virtual network. |
| <a name="output_name"></a> [name](#output\_name) | Name of the virtual network. |
<!-- END_TF_DOCS -->
