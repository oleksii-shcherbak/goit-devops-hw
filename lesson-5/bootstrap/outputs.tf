output "state_bucket_name" {
  description = "S3 bucket name to pass to Terraform init."
  value       = module.s3_backend.bucket_name
}

output "s3_bucket_url" {
  description = "S3 URI for the Terraform state bucket."
  value       = module.s3_backend.bucket_url
}

output "dynamodb_table_name" {
  description = "DynamoDB table used for Terraform state locking."
  value       = module.s3_backend.dynamodb_table_name
}
