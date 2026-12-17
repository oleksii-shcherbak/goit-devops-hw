mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }
}

run "backend_outputs" {
  command = apply

  assert {
    condition     = output.state_bucket_name == "final-devops-tfstate-123456789012-us-west-2"
    error_message = "The default state bucket name must include the AWS account and Region."
  }

  assert {
    condition     = output.s3_bucket_url == "s3://${output.state_bucket_name}"
    error_message = "The backend must expose the S3 URI."
  }

  assert {
    condition     = output.dynamodb_table_name == "final-devops-locks"
    error_message = "The bootstrap table name must match backend.tf."
  }
}
