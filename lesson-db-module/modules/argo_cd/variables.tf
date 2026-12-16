variable "repo_url" {
  description = "Public GitOps repository watched by Argo CD."
  type        = string
}

variable "destination" {
  description = "Namespace for the Django workload."
  type        = string
}
