output "grafana_port_forward" {
  description = "Command to open Grafana locally."
  value       = "kubectl -n ${helm_release.monitoring.namespace} port-forward svc/grafana 3000:80"
}

output "prometheus_port_forward" {
  description = "Command to open Prometheus locally."
  value       = "kubectl -n ${helm_release.monitoring.namespace} port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090"
}

output "grafana_admin_password_command" {
  description = "Command to decode the Grafana admin password."
  value       = "kubectl -n ${helm_release.monitoring.namespace} get secret grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo"
}
