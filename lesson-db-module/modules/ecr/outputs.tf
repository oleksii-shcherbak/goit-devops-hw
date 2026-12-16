output "repository_url" {
  description = "Fully qualified URL of the ECR repository."
  value       = aws_ecr_repository.this.repository_url
}

output "repository_arn" {
  description = "ARN for policies scoped to this image repository."
  value       = aws_ecr_repository.this.arn
}
