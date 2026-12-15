output "port_forward" {
  description = "Local Jenkins access command."
  value       = "kubectl -n jenkins port-forward svc/${helm_release.jenkins.name} 8080:8080"
}
