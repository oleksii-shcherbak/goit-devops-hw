mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_resource "aws_ecr_repository" {
    defaults = {
      repository_url = "123456789012.dkr.ecr.us-west-2.amazonaws.com/lesson-5-ecr"
    }
  }
}

run "workload_outputs" {
  command = apply

  assert {
    condition     = length(output.public_subnet_ids) == 3 && length(output.private_subnet_ids) == 3
    error_message = "The workload must expose three public and three private subnets."
  }

  assert {
    condition     = length(toset(concat(output.public_subnet_ids, output.private_subnet_ids))) == 6
    error_message = "Each subnet must have a distinct ID."
  }

  assert {
    condition     = output.ecr_repository_url == "123456789012.dkr.ecr.us-west-2.amazonaws.com/lesson-5-ecr"
    error_message = "The workload must expose the ECR repository URL."
  }
}
