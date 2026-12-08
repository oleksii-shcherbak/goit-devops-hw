variable "ecr_principal_arn" {
  description = "Optional IAM role or user ARN to delegate image push and pull permissions to."
  type        = string
  default     = null
}
