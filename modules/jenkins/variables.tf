variable "source_repo_url" {
  description = "Jenkinsfile source repository."
  type        = string
}

variable "gitops_ssh_url" {
  description = "GitOps repository writable with the deploy key."
  type        = string
}

variable "ecr_repository_url" {
  description = "Destination for Kaniko builds."
  type        = string
}

variable "kaniko_role_arn" {
  description = "IRSA role scoped to the destination ECR repository."
  type        = string
}

variable "gitops_https_url" {
  description = "Public HTTPS URL used to clone the GitOps repository."
  type        = string
}
