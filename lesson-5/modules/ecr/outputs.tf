output "repository_url" {
  description = "Fully qualified URL of the ECR repository."
  value       = aws_ecr_repository.this.repository_url
}
