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
      Project   = "lesson-8-9"
      ManagedBy = "Terraform"
    }
  }
}

data "terraform_remote_state" "foundation" {
  backend = "s3"

  config = {
    bucket = var.state_bucket_name
    key    = "lesson-5/terraform.tfstate"
    region = "us-west-2"
  }
}

module "eks" {
  source             = "../modules/eks"
  cluster_name       = "lesson-8-9"
  private_subnet_ids = data.terraform_remote_state.foundation.outputs.private_subnet_ids
  operator_cidr      = var.operator_cidr
  ecr_repository_arn = data.terraform_remote_state.foundation.outputs.ecr_repository_arn
}
