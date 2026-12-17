output "jenkins_port_forward" {
  description = "Command to open Jenkins locally."
  value       = module.jenkins.port_forward
}

output "argocd_port_forward" {
  description = "Command to open Argo CD locally."
  value       = module.argo_cd.port_forward
}

output "jenkins_admin_password_command" {
  description = "Command to retrieve the Jenkins admin password."
  value       = module.jenkins.admin_password_command
}

output "argocd_admin_password_command" {
  description = "Command to retrieve the initial Argo CD admin password."
  value       = module.argo_cd.admin_password_command
}

output "grafana_port_forward" {
  description = "Command to open Grafana locally."
  value       = module.monitoring.grafana_port_forward
}

output "grafana_admin_password_command" {
  description = "Command to retrieve the Grafana admin password."
  value       = module.monitoring.grafana_admin_password_command
}

output "prometheus_port_forward" {
  description = "Command to open Prometheus locally."
  value       = module.monitoring.prometheus_port_forward
}
