variable "ecr_name" {
  description = "Name of the image repository."
  type        = string
}

variable "scan_on_push" {
  description = "Scan newly pushed images for vulnerabilities."
  type        = bool
}

variable "principal_arn" {
  description = "IAM principal allowed to push and pull images; defaults to the current account."
  type        = string
  default     = null
}
