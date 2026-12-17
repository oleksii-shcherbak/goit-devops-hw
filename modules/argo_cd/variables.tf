variable "repo_url" {
  description = "Public GitOps repository watched by Argo CD."
  type        = string
}

variable "destination" {
  description = "Namespace for the Django workload."
  type        = string
}

variable "database_host" {
  description = "Private RDS writer endpoint."
  type        = string
}

variable "database_port" {
  description = "PostgreSQL port."
  type        = number
}

variable "database_name" {
  description = "Database created by RDS."
  type        = string
}
