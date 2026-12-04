# Subnet module

Creates one subnet. Supports optional delegation (needed for App Service VNet integration) and control of default outbound internet access.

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
| [azurerm_subnet.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_address_prefixes"></a> [address\_prefixes](#input\_address\_prefixes) | IP ranges for the subnet, for example ["10.10.0.0/26"]. | `list(string)` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the subnet. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group of the virtual network. | `string` | n/a | yes |
| <a name="input_virtual_network_name"></a> [virtual\_network\_name](#input\_virtual\_network\_name) | Name of the virtual network to create the subnet in. | `string` | n/a | yes |
| <a name="input_default_outbound_access_enabled"></a> [default\_outbound\_access\_enabled](#input\_default\_outbound\_access\_enabled) | Allow outbound internet access without a NAT gateway or firewall. Set to false for subnets that only hold private endpoints. | `bool` | `false` | no |
| <a name="input_delegation"></a> [delegation](#input\_delegation) | Hand this subnet to one Azure service. Leave null for no delegation. | <pre>object({<br/>    name         = string<br/>    service_name = string<br/>    actions      = optional(list(string), [])<br/>  })</pre> | `null` | no |
| <a name="input_private_endpoint_network_policies"></a> [private\_endpoint\_network\_policies](#input\_private\_endpoint\_network\_policies) | Network policies for private endpoints in this subnet. One of Disabled, Enabled, NetworkSecurityGroupEnabled, RouteTableEnabled. | `string` | `"Disabled"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_address_prefixes"></a> [address\_prefixes](#output\_address\_prefixes) | IP ranges of the subnet. |
| <a name="output_id"></a> [id](#output\_id) | ID of the subnet. |
| <a name="output_name"></a> [name](#output\_name) | Name of the subnet. |
<!-- END_TF_DOCS -->
