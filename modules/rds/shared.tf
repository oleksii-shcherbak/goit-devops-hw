locals {
  aws_engine = var.use_aurora ? (var.engine == "postgres" ? "aurora-postgresql" : "aurora-mysql") : var.engine
  port       = var.engine == "postgres" ? 5432 : 3306
  zones      = distinct(data.aws_subnet.database[*].availability_zone)

  postgres_parameters = {
    max_connections = { value = tostring(var.tuning.max_connections), apply_method = "pending-reboot" }
    log_statement   = { value = var.tuning.log_statement, apply_method = "immediate" }
    work_mem        = { value = tostring(var.tuning.work_mem_kb), apply_method = "immediate" }
  }
  mysql_parameters = {
    max_connections  = { value = tostring(var.tuning.max_connections), apply_method = "immediate" }
    slow_query_log   = { value = var.tuning.slow_query_log ? "1" : "0", apply_method = "immediate" }
    sort_buffer_size = { value = tostring(var.tuning.sort_buffer_size_bytes), apply_method = "immediate" }
  }

  final_snapshot_identifier = var.skip_final_snapshot ? null : coalesce(var.final_snapshot_identifier, "${var.identifier}-final")
}

data "aws_rds_engine_version" "selected" {
  engine  = local.aws_engine
  version = var.engine_version
}

data "aws_subnet" "database" {
  count = length(var.subnet_ids)
  id    = var.subnet_ids[count.index]
}

resource "aws_db_subnet_group" "database" {
  name       = var.identifier
  subnet_ids = var.subnet_ids

  lifecycle {
    precondition {
      condition     = length(local.zones) >= 2 && alltrue([for subnet in data.aws_subnet.database : subnet.vpc_id == var.vpc_id])
      error_message = "Database subnets must span two or more Availability Zones in the supplied VPC."
    }
  }
}

resource "aws_security_group" "database" {
  name        = var.identifier
  description = "Private database access from approved client security groups"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "client" {
  count = length(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = var.allowed_security_group_ids[count.index]
  description                  = "Database traffic from an approved client"
  ip_protocol                  = "tcp"
  from_port                    = local.port
  to_port                      = local.port
}

resource "aws_db_parameter_group" "database" {
  name_prefix = "${var.identifier}-"
  family      = data.aws_rds_engine_version.selected.parameter_group_family
  description = "Engine-specific database instance settings"

  dynamic "parameter" {
    for_each = var.engine == "postgres" ? local.postgres_parameters : local.mysql_parameters

    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
