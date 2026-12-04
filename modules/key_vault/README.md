# Key Vault module

Creates an RBAC-enabled Key Vault with public access turned off, grants Secrets Officer to the listed identities, and stores secrets as write-only values (never saved in state).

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
| [azurerm_key_vault.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault) | resource |
| [azurerm_role_assignment.secrets_officer](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the Key Vault. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the Key Vault. Must be globally unique, 3 to 24 characters, letters, numbers and hyphens. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to create the Key Vault in. | `string` | n/a | yes |
| <a name="input_tenant_id"></a> [tenant\_id](#input\_tenant\_id) | Microsoft Entra tenant ID that the Key Vault trusts. | `string` | n/a | yes |
| <a name="input_allowed_ip_addresses"></a> [allowed\_ip\_addresses](#input\_allowed\_ip\_addresses) | Public IPv4 addresses allowed through the firewall, for example the machine running Terraform. Empty list means private endpoint access only. | `list(string)` | `[]` | no |
| <a name="input_purge_protection_enabled"></a> [purge\_protection\_enabled](#input\_purge\_protection\_enabled) | Stop anyone from permanently deleting the vault before the retention period ends. Cannot be turned off once on. | `bool` | `true` | no |
| <a name="input_secrets_officer_principal_ids"></a> [secrets\_officer\_principal\_ids](#input\_secrets\_officer\_principal\_ids) | Identities that can create and update secrets. The key is a label you choose, the value is the object ID. | `map(string)` | `{}` | no |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | Key Vault pricing tier: standard or premium. | `string` | `"standard"` | no |
| <a name="input_soft_delete_retention_days"></a> [soft\_delete\_retention\_days](#input\_soft\_delete\_retention\_days) | Days a deleted vault or secret can still be recovered. Between 7 and 90. | `number` | `90` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to add to the Key Vault and its secrets. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | ID of the Key Vault. |
| <a name="output_name"></a> [name](#output\_name) | Name of the Key Vault. |
| <a name="output_vault_uri"></a> [vault\_uri](#output\_vault\_uri) | URI of the Key Vault, for example https://kv-name.vault.azure.net/. |
<!-- END_TF_DOCS -->
