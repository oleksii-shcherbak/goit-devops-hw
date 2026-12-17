output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.this.name
}

output "kaniko_role_arn" {
  description = "IAM role for the Jenkins Kaniko service account."
  value       = aws_iam_role.workload["kaniko"].arn
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_security_group_id" {
  description = "Primary EKS security group used by the managed nodes."
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}
