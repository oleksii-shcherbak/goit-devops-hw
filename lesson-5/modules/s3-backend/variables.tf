variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string
}

variable "table_name" {
  description = "Name of the DynamoDB state lock table."
  type        = string
}

variable "force_destroy" {
  description = "Allow destroy to remove existing object versions and delete markers."
  type        = bool
  default     = false
}
