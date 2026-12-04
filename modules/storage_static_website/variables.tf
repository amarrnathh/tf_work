variable "storage_account_id" {
  description = "ID of the storage account to turn static website hosting on for."
  type        = string
}

variable "index_document" {
  description = "File served for the site root, for example index.html."
  type        = string
  default     = "index.html"
}

variable "error_404_document" {
  description = "File served when a page is not found, for example 404.html."
  type        = string
  default     = "404.html"
}
