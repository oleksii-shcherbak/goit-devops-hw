variable "vpc_name" {
  description = "Name prefix for the network resources."
  type        = string
}

variable "vpc_cidr_block" {
  description = "IPv4 CIDR block assigned to the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones for the paired public and private subnets."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) > 0 && length(var.availability_zones) == length(distinct(var.availability_zones))
    error_message = "Provide at least one availability zone, with no duplicates."
  }
}

variable "public_subnets" {
  description = "One public subnet CIDR for each availability zone, in the same order."
  type        = list(string)

  validation {
    condition     = length(var.public_subnets) == length(var.availability_zones)
    error_message = "Provide one public subnet per availability zone."
  }
}

variable "private_subnets" {
  description = "One private subnet CIDR for each availability zone, in the same order."
  type        = list(string)

  validation {
    condition     = length(var.private_subnets) == length(var.availability_zones)
    error_message = "Provide one private subnet per availability zone."
  }
}
