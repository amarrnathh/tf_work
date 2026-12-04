variable "subscription_id" {
  type = string
}

variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "address_space" {
  type = string
}

variable "subnet_prefix" {
  type = string
}

variable "app_service_plan_sku" {
  type = string
}

variable "app_service_plan_worker_count" {
  type = number
}

variable "storage_replication_type" {
  type = string
}

variable "database_connection_string" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "database_connection_string_version" {
  type = number
}
