variable "state_bucket_name" {
  description = "Bucket containing the Lesson 5 foundation state."
  type        = string
}

variable "operator_cidr" {
  description = "IPv4 CIDR allowed to reach the public EKS API endpoint."
  type        = string

  validation {
    condition     = can(regex("/32$", var.operator_cidr)) && can(cidrnetmask(var.operator_cidr))
    error_message = "Use the operator's public IPv4 address with a /32 suffix."
  }
}
