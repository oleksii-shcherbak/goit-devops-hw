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
      Project   = "lesson-5"
      ManagedBy = "Terraform"
    }
  }
}

module "vpc" {
  source             = "../modules/vpc"
  vpc_name           = "lesson-5-vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  availability_zones = ["us-west-2a", "us-west-2b", "us-west-2c"]
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}

module "ecr" {
  source        = "../modules/ecr"
  ecr_name      = "lesson-5-ecr"
  scan_on_push  = true
  principal_arn = var.ecr_principal_arn
}
