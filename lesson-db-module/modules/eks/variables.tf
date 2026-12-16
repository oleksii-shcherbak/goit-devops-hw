variable "cluster_name" {
  description = "Name for the EKS cluster and its IAM roles."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets of the Lesson 5 VPC."
  type        = list(string)
}

variable "operator_cidr" {
  description = "Public IPv4 /32 of the operator."
  type        = string
}

variable "ecr_repository_arn" {
  description = "Only ECR repository the Jenkins build agent can push to."
  type        = string
}
