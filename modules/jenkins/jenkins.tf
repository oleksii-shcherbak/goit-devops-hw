resource "kubernetes_namespace_v1" "jenkins" {
  metadata {
    name = "jenkins"
  }
}

resource "kubernetes_service_account_v1" "kaniko" {
  metadata {
    name      = "kaniko"
    namespace = kubernetes_namespace_v1.jenkins.metadata[0].name

    annotations = {
      "eks.amazonaws.com/role-arn" = var.kaniko_role_arn
    }
  }
}

resource "kubernetes_config_map_v1" "pipeline" {
  metadata {
    name      = "pipeline-settings"
    namespace = kubernetes_namespace_v1.jenkins.metadata[0].name
  }

  data = {
    ECR_REPOSITORY_URL = var.ecr_repository_url
    GITOPS_SSH_URL     = var.gitops_ssh_url
    GITOPS_HTTPS_URL   = var.gitops_https_url
  }
}

resource "kubernetes_storage_class_v1" "jenkins" {
  metadata {
    name = "jenkins-gp3"
  }

  storage_provisioner = "ebs.csi.aws.com"
  reclaim_policy      = "Delete"
  volume_binding_mode = "WaitForFirstConsumer"

  parameters = {
    type      = "gp3"
    encrypted = "true"
  }
}

resource "helm_release" "jenkins" {
  name       = "jenkins"
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  version    = "5.15.11"
  namespace  = kubernetes_namespace_v1.jenkins.metadata[0].name
  timeout    = 900

  values = [templatefile("${path.module}/values.yaml", {
    source_repo_url = var.source_repo_url
    storage_class   = kubernetes_storage_class_v1.jenkins.metadata[0].name
  })]
}
