terraform {
  required_providers {
    helm = {
      source = "hashicorp/helm"
    }
  }
}

resource "helm_release" "monitoring" {
  name             = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "96.6.0"
  namespace        = "monitoring"
  create_namespace = true
  timeout          = 900

  values = [file("${path.module}/values.yaml")]
}
