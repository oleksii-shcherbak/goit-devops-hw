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

module "vpc" {
  source             = "./modules/vpc"
  vpc_name           = "final-devops-vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  availability_zones = ["us-west-2a", "us-west-2b", "us-west-2c"]
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}

module "ecr" {
  source       = "./modules/ecr"
  ecr_name     = "final-devops"
  scan_on_push = true
}

module "eks" {
  source             = "./modules/eks"
  cluster_name       = "final-devops"
  private_subnet_ids = module.vpc.private_subnet_ids
  operator_cidr      = var.operator_cidr
  ecr_repository_arn = module.ecr.repository_arn
}

module "rds" {
  source                     = "./modules/rds"
  identifier                 = "final-devops-db"
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.eks.cluster_security_group_id]
  instance_class             = "db.t4g.medium"
  deletion_protection        = false
  skip_final_snapshot        = true
}
