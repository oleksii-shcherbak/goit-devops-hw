variable "state_bucket_name" {
  description = "Bucket containing the AWS infrastructure state."
  type        = string
}

variable "kubeconfig_path" {
  description = "Absolute path to the dedicated EKS kubeconfig."
  type        = string
}

variable "source_repo_url" {
  description = "Public Git repository containing the Jenkinsfile."
  type        = string
  default     = "https://github.com/oleksii-shcherbak/goit-devops-hw.git"
}

variable "gitops_repo_url" {
  description = "Public HTTPS URL that Argo CD reads."
  type        = string
  default     = "https://github.com/oleksii-shcherbak/goit-devops-final-gitops.git"
}

variable "gitops_ssh_url" {
  description = "SSH URL of the same GitOps repository for the Jenkins deploy key."
  type        = string
  default     = "git@github.com:oleksii-shcherbak/goit-devops-final-gitops.git"
}
