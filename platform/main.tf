terraform {
  required_version = ">= 1.14.9, < 2.0"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

provider "helm" {
  kubernetes = {
    config_path = var.kubeconfig_path
  }
}

provider "kubernetes" {
  config_path = var.kubeconfig_path
}

data "terraform_remote_state" "infra" {
  backend = "s3"

  config = {
    bucket = var.state_bucket_name
    key    = "final-project/terraform.tfstate"
    region = "us-west-2"
  }
}

resource "kubernetes_namespace_v1" "django" {
  metadata {
    name = "django"
  }
}

module "jenkins" {
  source             = "../modules/jenkins"
  source_repo_url    = var.source_repo_url
  gitops_ssh_url     = var.gitops_ssh_url
  gitops_https_url   = var.gitops_repo_url
  ecr_repository_url = data.terraform_remote_state.infra.outputs.ecr_repository_url
  kaniko_role_arn    = data.terraform_remote_state.infra.outputs.kaniko_role_arn
}

module "argo_cd" {
  source        = "../modules/argo_cd"
  repo_url      = var.gitops_repo_url
  destination   = kubernetes_namespace_v1.django.metadata[0].name
  database_host = data.terraform_remote_state.infra.outputs.database_endpoint
  database_port = data.terraform_remote_state.infra.outputs.database_port
  database_name = data.terraform_remote_state.infra.outputs.database_name

  depends_on = [module.monitoring]
}

module "monitoring" {
  source = "../modules/monitoring"
}
