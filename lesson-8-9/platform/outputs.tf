output "jenkins_port_forward" {
  description = "Command to open Jenkins locally."
  value       = module.jenkins.port_forward
}

output "argocd_port_forward" {
  description = "Command to open Argo CD locally."
  value       = module.argo_cd.port_forward
}
