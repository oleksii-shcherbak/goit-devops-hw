output "cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint."
  value       = module.eks.cluster_endpoint
}

output "ecr_repository_url" {
  description = "ECR repository for the Django image."
  value       = module.ecr.repository_url
}

output "kaniko_role_arn" {
  description = "IAM role used by the Jenkins build agent."
  value       = module.eks.kaniko_role_arn
}

output "database_endpoint" {
  description = "RDS writer hostname."
  value       = module.rds.endpoint
}

output "database_port" {
  description = "PostgreSQL port."
  value       = module.rds.port
}

output "database_name" {
  description = "PostgreSQL database created by RDS."
  value       = module.rds.database_name
}

output "master_secret_arn" {
  description = "ARN of the AWS-managed RDS credentials."
  value       = module.rds.master_secret_arn
}
