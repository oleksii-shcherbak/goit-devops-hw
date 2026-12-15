output "bucket_name" {
  description = "Name of the state bucket."
  value       = aws_s3_bucket.state.bucket
}

output "bucket_url" {
  description = "S3 URI for the state bucket."
  value       = "s3://${aws_s3_bucket.state.bucket}"
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB state lock table."
  value       = aws_dynamodb_table.locks.name
}
