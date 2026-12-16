output "port_forward" {
  description = "Local Argo CD access command."
  value       = "kubectl -n ${helm_release.argo_cd.namespace} port-forward svc/argocd-server 8443:443"
}
