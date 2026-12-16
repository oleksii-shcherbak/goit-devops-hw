output "endpoint" {
  description = "Hostname of the database writer endpoint."
  value       = module.rds.endpoint
}

output "port" {
  description = "TCP port of the selected engine."
  value       = module.rds.port
}

output "security_group_id" {
  description = "Database security group."
  value       = module.rds.security_group_id
}

output "master_secret_arn" {
  description = "ARN for looking up the AWS-managed master credentials."
  value       = module.rds.master_secret_arn
}
