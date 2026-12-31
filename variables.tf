variable "mssql_managed_databases" {
  description = <<EOT
Map of mssql_managed_databases, attributes below
Required:
    - managed_instance_id
    - name
Optional:
    - short_term_retention_days
    - tags
    - long_term_retention_policy (block):
        - monthly_retention (optional)
        - week_of_year (optional)
        - weekly_retention (optional)
        - yearly_retention (optional)
    - point_in_time_restore (block):
        - restore_point_in_time (required)
        - source_database_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    managed_instance_id       = string
    name                      = string
    short_term_retention_days = optional(number)
    tags                      = optional(map(string))
    long_term_retention_policy = optional(object({
      monthly_retention = optional(string)
      week_of_year      = optional(number)
      weekly_retention  = optional(string)
      yearly_retention  = optional(string)
    }))
    point_in_time_restore = optional(object({
      restore_point_in_time = string
      source_database_id    = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_databases : (
        can(regex("^[^<>*%&:\\\\\\/?]{0,127}[^\\s.<>*%&:\\\\\\/?]$", v.name))
      )
    ])
    error_message = "can't end with '.' or ' ', can't contain '<,>,*,%,&,:,\\,/,?' or control characters, and can't have more than 128 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_databases : (
        v.long_term_retention_policy == null || (v.long_term_retention_policy.week_of_year == null || (v.long_term_retention_policy.week_of_year >= 0 && v.long_term_retention_policy.week_of_year <= 52))
      )
    ])
    error_message = "must be between 0 and 52"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_databases : (
        v.short_term_retention_days == null || (v.short_term_retention_days >= 1 && v.short_term_retention_days <= 35)
      )
    ])
    error_message = "must be between 1 and 35"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_databases : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 9 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

