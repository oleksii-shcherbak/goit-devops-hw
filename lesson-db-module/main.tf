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
      Project   = "lesson-db-module"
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

module "rds" {
  source                     = "./modules/rds"
  identifier                 = var.database.identifier
  vpc_id                     = data.terraform_remote_state.foundation.outputs.vpc_id
  subnet_ids                 = data.terraform_remote_state.foundation.outputs.private_subnet_ids
  allowed_security_group_ids = var.database.allowed_security_group_ids

  use_aurora                = var.database.use_aurora
  engine                    = var.database.engine
  engine_version            = var.database.engine_version
  instance_class            = var.database.instance_class
  multi_az                  = var.database.multi_az
  deletion_protection       = var.database.deletion_protection
  skip_final_snapshot       = var.database.skip_final_snapshot
  final_snapshot_identifier = var.database.final_snapshot_identifier
}
