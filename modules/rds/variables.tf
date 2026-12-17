variable "identifier" {
  description = "Prefix for database and supporting resource names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,39}$", var.identifier)) && !endswith(var.identifier, "-") && !strcontains(var.identifier, "--")
    error_message = "Use up to 40 lowercase letters, digits, or single hyphens, beginning with a letter and ending with a letter or digit."
  }
}

variable "vpc_id" {
  description = "VPC containing the database subnets and client security groups."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs spanning at least two Availability Zones."
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Client security groups allowed to connect to the database port."
  type        = list(string)
  default     = []
}

variable "use_aurora" {
  description = "Choose Aurora instead of a standard RDS instance."
  type        = bool
  default     = false
}

variable "engine" {
  description = "Engine family, either postgres or mysql in both deployment modes."
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.engine)
    error_message = "Choose postgres or mysql."
  }
}

variable "engine_version" {
  description = "AWS engine version for the selected mode. Null selects the regional default."
  type        = string
  default     = null
}

variable "instance_class" {
  description = "Provisioned instance class supported by the selected engine."
  type        = string
  default     = "db.t4g.medium"
}

variable "multi_az" {
  description = "Enable RDS Multi-AZ or add an Aurora failover reader in a second Availability Zone."
  type        = bool
  default     = false
}

variable "database_name" {
  description = "Name of the initial database."
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Master username. AWS generates the password in Secrets Manager."
  type        = string
  default     = "dbadmin"
}

variable "allocated_storage" {
  description = "Initial gp3 storage in GiB for standard RDS. Aurora manages storage automatically."
  type        = number
  default     = 20
}

variable "backup_retention_period" {
  description = "Automated backup retention in days."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 35 && floor(var.backup_retention_period) == var.backup_retention_period
    error_message = "Use a whole number between 1 and 35 days."
  }
}

variable "deletion_protection" {
  description = "Protect the database against accidental deletion."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when intentionally destroying disposable databases."
  type        = bool
  default     = false
}

variable "final_snapshot_identifier" {
  description = "Optional name for the final snapshot. Defaults to the database identifier plus -final."
  type        = string
  default     = null
}

variable "tuning" {
  description = "Engine-specific instance parameters. PostgreSQL uses log_statement and work_mem_kb. MySQL uses slow_query_log and sort_buffer_size_bytes."
  type = object({
    max_connections        = optional(number, 100)
    log_statement          = optional(string, "none")
    work_mem_kb            = optional(number, 4096)
    slow_query_log         = optional(bool, true)
    sort_buffer_size_bytes = optional(number, 262144)
  })
  default = {}

  validation {
    condition = (
      contains(["none", "ddl", "mod", "all"], var.tuning.log_statement) &&
      alltrue([for value in [var.tuning.max_connections, var.tuning.work_mem_kb, var.tuning.sort_buffer_size_bytes] : value > 0 && value == floor(value)])
    )
    error_message = "Use a valid PostgreSQL log_statement and positive whole numbers for connection and memory limits."
  }
}
