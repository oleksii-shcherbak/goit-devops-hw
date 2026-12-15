output "vpc_id" {
  description = "ID of the lesson VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs in the configured availability zone order."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs in the configured availability zone order."
  value       = module.vpc.private_subnet_ids
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway serving the private subnets."
  value       = module.vpc.nat_gateway_id
}

output "ecr_repository_url" {
  description = "ECR repository endpoint used to tag images."
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ARN of the ECR repository."
  value       = module.ecr.repository_arn
}
