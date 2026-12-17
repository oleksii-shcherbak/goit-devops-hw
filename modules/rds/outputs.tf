output "endpoint" {
  description = "Hostname of the RDS instance or Aurora cluster writer endpoint."
  value       = var.use_aurora ? aws_rds_cluster.database[0].endpoint : aws_db_instance.database[0].address
}

output "port" {
  description = "Database TCP port."
  value       = local.port
}

output "security_group_id" {
  description = "ID of the database security group."
  value       = aws_security_group.database.id
}

output "master_secret_arn" {
  description = "ARN of the AWS-managed master credentials secret."
  value = var.use_aurora ? (
    aws_rds_cluster.database[0].master_user_secret[0].secret_arn
    ) : (
    aws_db_instance.database[0].master_user_secret[0].secret_arn
  )
}

output "database_name" {
  description = "Database created when the instance or cluster initializes."
  value       = var.database_name
}
