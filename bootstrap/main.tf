terraform {
  required_version = ">= 1.14.9, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"

  default_tags {
    tags = {
      Project   = "final-devops"
      ManagedBy = "Terraform"
    }
  }
}

variable "bucket_name" {
  description = "Optional globally unique name for the Terraform state bucket."
  type        = string
  default     = null
}

variable "allow_state_bucket_deletion" {
  description = "Allow destroy to empty the versioned state bucket after the workload stack is destroyed."
  type        = bool
  default     = false
}

data "aws_caller_identity" "current" {}

module "s3_backend" {
  source        = "../modules/s3-backend"
  bucket_name   = coalesce(var.bucket_name, "final-devops-tfstate-${data.aws_caller_identity.current.account_id}-us-west-2")
  table_name    = "final-devops-locks"
  force_destroy = var.allow_state_bucket_deletion
}
