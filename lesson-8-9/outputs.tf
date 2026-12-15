output "cluster_name" {
  description = "Name to use with aws eks update-kubeconfig."
  value       = module.eks.cluster_name
}

output "vpc_id" {
  description = "VPC inherited from the Lesson 5 foundation state."
  value       = data.terraform_remote_state.foundation.outputs.vpc_id
}

output "ecr_repository_url" {
  description = "ECR repository for the Django image."
  value       = data.terraform_remote_state.foundation.outputs.ecr_repository_url
}

output "kaniko_role_arn" {
  description = "IAM role for image builds."
  value       = module.eks.kaniko_role_arn
}
