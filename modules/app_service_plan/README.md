# App Service plan module

Creates a Linux App Service plan. Use B1 or higher, because Free and Shared plans do not support VNet integration or private endpoints.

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
| [azurerm_service_plan.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/service_plan) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the plan. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the App Service plan. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to create the plan in. | `string` | n/a | yes |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | Plan size, for example B1, S1 or P1v3. Basic (B1) or higher is needed for VNet integration and private endpoints. | `string` | `"B1"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to add to the plan. | `map(string)` | `{}` | no |
| <a name="input_worker_count"></a> [worker\_count](#input\_worker\_count) | Number of instances to run. | `number` | `1` | no |
| <a name="input_zone_balancing_enabled"></a> [zone\_balancing\_enabled](#input\_zone\_balancing\_enabled) | Spread instances across availability zones. Needs a Premium SKU, a region with zones, and at least 2 workers. | `bool` | `false` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | ID of the App Service plan. |
| <a name="output_name"></a> [name](#output\_name) | Name of the App Service plan. |
<!-- END_TF_DOCS -->
