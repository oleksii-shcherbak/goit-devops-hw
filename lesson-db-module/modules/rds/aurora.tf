resource "aws_rds_cluster_parameter_group" "database" {
  count = var.use_aurora ? 1 : 0

  name_prefix = "${var.identifier}-"
  family      = data.aws_rds_engine_version.selected.parameter_group_family
  description = "Cluster parameter group for the selected Aurora engine"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_rds_cluster" "database" {
  count = var.use_aurora ? 1 : 0

  cluster_identifier          = var.identifier
  engine                      = local.aws_engine
  engine_version              = data.aws_rds_engine_version.selected.version_actual
  database_name               = var.database_name
  master_username             = var.master_username
  manage_master_user_password = true
  port                        = local.port
  storage_encrypted           = true

  db_subnet_group_name            = aws_db_subnet_group.database.name
  vpc_security_group_ids          = [aws_security_group.database.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.database[0].name

  backup_retention_period   = var.backup_retention_period
  copy_tags_to_snapshot     = true
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = local.final_snapshot_identifier
}

resource "aws_rds_cluster_instance" "writer" {
  count = var.use_aurora ? 1 : 0

  identifier              = "${var.identifier}-writer"
  cluster_identifier      = aws_rds_cluster.database[0].id
  engine                  = aws_rds_cluster.database[0].engine
  engine_version          = aws_rds_cluster.database[0].engine_version
  instance_class          = var.instance_class
  availability_zone       = try(local.zones[0], null)
  db_subnet_group_name    = aws_db_subnet_group.database.name
  db_parameter_group_name = aws_db_parameter_group.database.name
  publicly_accessible     = false
}

resource "aws_rds_cluster_instance" "reader" {
  count = var.use_aurora && var.multi_az ? 1 : 0

  identifier              = "${var.identifier}-reader"
  cluster_identifier      = aws_rds_cluster.database[0].id
  engine                  = aws_rds_cluster.database[0].engine
  engine_version          = aws_rds_cluster.database[0].engine_version
  instance_class          = var.instance_class
  availability_zone       = try(local.zones[1], null)
  db_subnet_group_name    = aws_db_subnet_group.database.name
  db_parameter_group_name = aws_db_parameter_group.database.name
  publicly_accessible     = false
  promotion_tier          = 1

  depends_on = [aws_rds_cluster_instance.writer]
}
