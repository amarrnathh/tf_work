output "subnet_ids" {
  description = "Example output from the module."
  value = {
    app      = module.app_subnet.id
    endpoint = module.endpoint_subnet.id
  }
}
