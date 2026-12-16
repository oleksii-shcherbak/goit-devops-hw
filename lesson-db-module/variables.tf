variable "state_bucket_name" {
  description = "S3 state bucket for the existing foundation and database stack."
  type        = string
}

variable "database" {
  description = "Database topology, engine, allowed clients, and deletion safeguards."
  type = object({
    identifier                 = optional(string, "lesson-db")
    allowed_security_group_ids = optional(list(string), [])
    use_aurora                 = optional(bool, false)
    engine                     = optional(string, "postgres")
    engine_version             = optional(string)
    instance_class             = optional(string, "db.t4g.medium")
    multi_az                   = optional(bool, false)
    deletion_protection        = optional(bool, true)
    skip_final_snapshot        = optional(bool, false)
    final_snapshot_identifier  = optional(string)
  })
  default = {}
}
