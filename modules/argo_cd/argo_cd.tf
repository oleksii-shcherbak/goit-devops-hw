resource "helm_release" "argo_cd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.12"
  namespace        = "argocd"
  create_namespace = true
  timeout          = 600

  values = [file("${path.module}/values.yaml")]
}

resource "helm_release" "applications" {
  name      = "gitops-apps"
  chart     = "${path.module}/charts"
  namespace = helm_release.argo_cd.namespace
  wait      = false

  values = [yamlencode({
    repoURL      = var.repo_url
    namespace    = var.destination
    databaseHost = var.database_host
    databasePort = tostring(var.database_port)
    databaseName = var.database_name
  })]
}
