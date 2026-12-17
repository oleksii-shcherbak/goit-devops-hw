output "port_forward" {
  description = "Local Jenkins access command."
  value       = "kubectl -n jenkins port-forward svc/${helm_release.jenkins.name} 8080:8080"
}

output "admin_password_command" {
  description = "Command to decode the Jenkins admin password."
  value       = "kubectl -n jenkins get secret jenkins -o jsonpath='{.data.jenkins-admin-password}' | base64 -d; echo"
}
