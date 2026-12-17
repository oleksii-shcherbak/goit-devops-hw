mock_provider "aws" {}

variables {
  identifier                 = "test-database"
  vpc_id                     = "vpc-12345678"
  subnet_ids                 = ["subnet-12345678", "subnet-87654321"]
  allowed_security_group_ids = ["sg-12345678"]
}

override_data {
  target = data.aws_subnet.database[0]
  values = {
    vpc_id            = "vpc-12345678"
    availability_zone = "us-west-2a"
  }
}

override_data {
  target = data.aws_subnet.database[1]
  values = {
    vpc_id            = "vpc-12345678"
    availability_zone = "us-west-2b"
  }
}

run "standard_postgres" {
  command = plan

  assert {
    condition     = length(aws_db_instance.database) == 1 && length(aws_rds_cluster.database) == 0
    error_message = "Standard RDS must create one instance and no Aurora cluster."
  }

  assert {
    condition     = aws_db_instance.database[0].engine == "postgres" && output.port == 5432
    error_message = "PostgreSQL must use the postgres engine and port 5432."
  }

  assert {
    condition     = output.database_name == aws_db_instance.database[0].db_name
    error_message = "The database name output must match the RDS instance."
  }

  assert {
    condition     = toset(aws_db_parameter_group.database.parameter[*].name) == toset(["max_connections", "log_statement", "work_mem"])
    error_message = "PostgreSQL must use PostgreSQL parameter names."
  }

  assert {
    condition     = aws_db_instance.database[0].storage_encrypted && aws_db_instance.database[0].manage_master_user_password && !aws_db_instance.database[0].publicly_accessible
    error_message = "Standard RDS must be private, encrypted, and use an AWS-managed password."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.client[0].from_port == 5432 && aws_vpc_security_group_ingress_rule.client[0].referenced_security_group_id == "sg-12345678"
    error_message = "Ingress must allow only the supplied client security group on the database port."
  }
}

run "standard_mysql_multi_az" {
  command = plan

  variables {
    engine   = "mysql"
    multi_az = true
  }

  assert {
    condition     = aws_db_instance.database[0].engine == "mysql" && aws_db_instance.database[0].multi_az && output.port == 3306
    error_message = "MySQL must use port 3306 and honor the RDS Multi-AZ input."
  }

  assert {
    condition     = toset(aws_db_parameter_group.database.parameter[*].name) == toset(["max_connections", "slow_query_log", "sort_buffer_size"])
    error_message = "MySQL must use MySQL parameter names."
  }
}

run "aurora_postgres_writer" {
  command = plan

  variables {
    use_aurora = true
  }

  assert {
    condition     = length(aws_db_instance.database) == 0 && length(aws_rds_cluster.database) == 1 && length(aws_rds_cluster_instance.writer) == 1 && length(aws_rds_cluster_instance.reader) == 0
    error_message = "Aurora single-writer mode must create a cluster and exactly one instance."
  }

  assert {
    condition     = aws_rds_cluster.database[0].engine == "aurora-postgresql" && aws_rds_cluster.database[0].manage_master_user_password && aws_rds_cluster.database[0].storage_encrypted && !aws_rds_cluster_instance.writer[0].publicly_accessible
    error_message = "Aurora PostgreSQL must be private and encrypted, with an AWS-managed password."
  }

  assert {
    condition     = output.database_name == aws_rds_cluster.database[0].database_name
    error_message = "The database name output must match the Aurora cluster."
  }
}

run "aurora_mysql_failover" {
  command = plan

  variables {
    use_aurora = true
    engine     = "mysql"
    multi_az   = true
  }

  assert {
    condition     = aws_rds_cluster.database[0].engine == "aurora-mysql" && aws_rds_cluster_instance.writer[0].availability_zone == "us-west-2a" && aws_rds_cluster_instance.reader[0].availability_zone == "us-west-2b"
    error_message = "Aurora Multi-AZ must provision the writer and failover reader in separate zones."
  }
}
