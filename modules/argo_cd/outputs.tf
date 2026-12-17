output "port_forward" {
  description = "Local Argo CD access command."
  value       = "kubectl -n ${helm_release.argo_cd.namespace} port-forward svc/argocd-server 8081:443"
}

output "admin_password_command" {
  description = "Command to decode the initial Argo CD admin password."
  value       = "kubectl -n ${helm_release.argo_cd.namespace} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"
}
