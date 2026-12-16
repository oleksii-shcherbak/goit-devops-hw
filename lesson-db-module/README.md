# RDS and Aurora

`modules/rds` provisions a private, encrypted database with a subnet group,
security group, and engine-specific parameter group. AWS manages the master
password in Secrets Manager.

```hcl
module "rds" {
  source                     = "./modules/rds"
  identifier                 = "application-db"
  vpc_id                     = var.vpc_id
  subnet_ids                 = var.private_subnet_ids
  allowed_security_group_ids = [var.application_security_group_id]
  engine                     = "postgres"
  instance_class             = "db.t4g.medium"
  use_aurora                 = true
  multi_az                   = true
}
```

| Module input | Purpose |
| --- | --- |
| `identifier` | Required name prefix. |
| `vpc_id`, `subnet_ids` | Required VPC and private subnets in at least two Availability Zones. |
| `allowed_security_group_ids` | Client security groups allowed to connect. Default is empty. |
| `use_aurora` | `false` creates one RDS instance. `true` creates an Aurora cluster and writer. |
| `engine`, `engine_version` | `postgres` or `mysql`. Set an AWS version for the selected mode or use the regional default. |
| `instance_class` | Provisioned class. Default is `db.t4g.medium`. |
| `multi_az` | Enables RDS Multi-AZ or adds an Aurora failover reader in a second zone. Default is `false`. |
| `database_name`, `master_username` | Initial database and admin username. Defaults are `appdb` and `dbadmin`. |
| `allocated_storage` | Standard RDS gp3 storage in GiB. Default is 20. |
| `backup_retention_period` | Backup retention in days. Default is 7. |
| `deletion_protection` | Defaults to `true`. |
| `skip_final_snapshot`, `final_snapshot_identifier` | Keep a final snapshot by default, named `<identifier>-final` unless overridden. |
| `tuning` | `max_connections` for both engines. PostgreSQL also accepts `log_statement` and `work_mem_kb`. MySQL accepts `slow_query_log` and `sort_buffer_size_bytes`. |

To change the mode, engine, version, or class, edit the corresponding input
and review the plan. Treat a mode or engine switch as a migration. Use a new
identifier and transfer data before retiring the old database.

## Run and verify

Run from `lesson-db-module/` with Terraform 1.14.9+, AWS CLI v2, and an
authenticated profile. For a fresh lab, create the state backend and VPC first.

```sh
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
export TF_VAR_state_bucket_name="$(terraform -chdir=bootstrap output -raw state_bucket_name)"
terraform -chdir=foundation init -backend-config="bucket=$TF_VAR_state_bucket_name"
terraform -chdir=foundation apply
terraform init -backend-config="bucket=$TF_VAR_state_bucket_name"
terraform plan
terraform apply
terraform output
```

For an existing foundation, export its bucket as `TF_VAR_state_bucket_name`
and start with the root `terraform init`. The root `database` object accepts
the topology, engine, class, ingress, and deletion options from the table.
For a disposable Aurora MySQL deployment, export this before planning.

```sh
export TF_VAR_database='{"identifier":"lesson-db-aurora","use_aurora":true,"engine":"mysql","multi_az":true,"deletion_protection":false,"skip_final_snapshot":true}'
```

Check the endpoint and the Secrets Manager ARN in `terraform output`.
To test all four engine and topology combinations locally, run
`terraform -chdir=modules/rds init` and `terraform -chdir=modules/rds test`.

## Clean up

If deletion protection is enabled, set `database.deletion_protection` to
`false` and apply it before destroying. Keep backups for databases with data
you need. Destroy the foundation and backend only for a dedicated lab.

```sh
terraform destroy
terraform -chdir=foundation destroy
terraform -chdir=bootstrap apply -var='allow_state_bucket_deletion=true'
terraform -chdir=bootstrap destroy -var='allow_state_bucket_deletion=true'
```
