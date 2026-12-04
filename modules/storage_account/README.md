# Storage account module

Creates a StorageV2 account with public access off and Microsoft Entra ID logins only, plus private blob containers created with for_each. Static website hosting is turned on by the storage_static_website module.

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
| [azurerm_storage_account.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the storage account. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the storage account. Must be globally unique, 3 to 24 lowercase letters and numbers. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to create the storage account in. | `string` | n/a | yes |
| <a name="input_allowed_ip_addresses"></a> [allowed\_ip\_addresses](#input\_allowed\_ip\_addresses) | Public IPv4 addresses allowed through the firewall, for example the machine running Terraform. Empty list means private endpoint access only. | `list(string)` | `[]` | no |
| <a name="input_blob_soft_delete_retention_days"></a> [blob\_soft\_delete\_retention\_days](#input\_blob\_soft\_delete\_retention\_days) | Days a deleted file can still be recovered. Between 1 and 365. | `number` | `7` | no |
| <a name="input_blob_versioning_enabled"></a> [blob\_versioning\_enabled](#input\_blob\_versioning\_enabled) | Keep older versions of a file when it is overwritten. | `bool` | `true` | no |
| <a name="input_container_soft_delete_retention_days"></a> [container\_soft\_delete\_retention\_days](#input\_container\_soft\_delete\_retention\_days) | Days a deleted container can still be recovered. Between 1 and 365. | `number` | `7` | no |
| <a name="input_containers"></a> [containers](#input\_containers) | Private blob containers to create. The key is the container name (3 to 63 lowercase letters, numbers and hyphens). | <pre>map(object({<br/>    metadata = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_replication_type"></a> [replication\_type](#input\_replication\_type) | How many copies Azure keeps and where: LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS. | `string` | `"LRS"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to add to the storage account. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_container_ids"></a> [container\_ids](#output\_container\_ids) | Container resource IDs, keyed by container name. Use these as role assignment scopes. |
| <a name="output_id"></a> [id](#output\_id) | ID of the storage account. |
| <a name="output_name"></a> [name](#output\_name) | Name of the storage account. |
| <a name="output_primary_blob_endpoint"></a> [primary\_blob\_endpoint](#output\_primary\_blob\_endpoint) | Blob endpoint URL. Resolves to the private endpoint IP from inside the VNet. |
| <a name="output_primary_web_endpoint"></a> [primary\_web\_endpoint](#output\_primary\_web\_endpoint) | Static website URL (works once static website hosting is turned on). Resolves to the private endpoint IP from inside the VNet. |
<!-- END_TF_DOCS -->
