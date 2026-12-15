output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.this.name
}

output "kaniko_role_arn" {
  description = "IAM role for the Jenkins Kaniko service account."
  value       = aws_iam_role.workload["kaniko"].arn
}
