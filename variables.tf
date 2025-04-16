################################################################################
# Variables
################################################################################

# Backup Schedule Variables

variable "hourly_retention_days" {
  description = "Number of days to retain hourly backups (set to 0 to disable)"
  type        = number
  default     = 1
}

variable "daily_retention_days" {
  description = "Number of days to retain daily backups (set to 0 to disable)"
  type        = number
  default     = 7
}

variable "weekly_retention_days" {
  description = "Number of days to retain weekly backups (set to 0 to disable)"
  type        = number
  default     = 30
}

variable "monthly_retention_days" {
  description = "Number of days to retain monthly backups (set to 0 to disable)"
  type        = number
  default     = 90
}

variable "yearly_retention_days" {
  description = "Number of days to retain yearly backups (set to 0 to disable)"
  type        = number
  default     = 365
}
variable "hourly_schedule" {
  description = "CRON expression for hourly backup schedule"
  type        = string
  default     = "cron(0 0/1 ? * * *)" # Default: At the top of every hour
}

variable "daily_schedule" {
  description = "CRON expression for daily backup schedule"
  type        = string
  default     = "cron(0 1 ? * * *)" # Default: 1 AM daily (1:00 AM Eastern Daylight Time  =  5:00 AM (5:00) UTC)
}

variable "weekly_schedule" {
  description = "CRON expression for weekly backup schedule"
  type        = string
  default     = "cron(0 2 ? * SAT *)" # Default: 2 AM every Saturday (2:00 AM (2:00) Eastern Daylight Time =  6:00 AM (6:00) UTC)   
}

variable "monthly_schedule" {
  description = "CRON expression for monthly backup schedule"
  type        = string
  default     = "cron(0 3 1 * ? *)" # Default: 3 AM on the 1st of each month (3:00 AM (3:00) Eastern Daylight Time =  7:00 AM (7:00) UTC)
}

variable "yearly_schedule" {
  description = "CRON expression for yearly backup schedule"
  type        = string
  default     = "cron(0 4 1 1 ? *)" # Default: 4 AM on January 1st of each year (4:00 AM (4:00) Eastern Daylight Time =  8:00 AM (8:00) UTC)
}

## Backup tag variables

variable "target_tag_key" {
  description = "Tag key to identify resources for backup"
  type        = string
  default     = "RRMS-Backup"
}

variable "additional_recovery_point_tags" {
  description = "Additional tags to apply to recovery points"
  type        = map(string)
  default     = {}
}

variable "target_tag_value" {
  description = "Tag value to identify resources for backup"
  type        = string
  default     = "true"
}
variable "copy_tags" {
  description = "Whether to copy tags from source resource to backup"
  type        = bool
  default     = true
}

# Backup name variables
variable "backup_vault_name" {
  description = "Name of the backup vault"
  type        = string
  default     = "rrms-ami-backup-vault"
}
variable "backup_plan_name" {
  description = "Name for the backup plan"
  type        = string
  default     = "RRMS-ami-backup-plan"
}
variable "backup_iam_role_name" {
  description = "Name of the IAM role for backup"
  type        = string
  default     = "rrms-backup-role"
}

variable "create_new_iam_resources" {
  description = "Whether to create a new IAM role for backup or lookup an existing one from the backup_iam_role_name variable"
  type = bool
  default = false
}

# Backup vault cross-region variables
variable "enable_cross_region_backup" {
  description = "Whether to enable cross-region backup"
  type        = bool
  default     = false
}

variable "backup_vault_cross_region" {
  description = "Region for the backup vault (used only if cross-region backup is enabled)"
  type        = string
  default     = "us-east-2"
}

# Other variables

variable "timezone" {
  description = "Time zone for backup schedule (default is EST): See: https://en.wikipedia.org/wiki/List_of_tz_database_timezones"
  type        = string
  default     = "EST5EDT" # Default: Eastern Standard Time (EST)
}

variable "prefix" {
  description = "Prefix for resources"
  type        = string
  default     = "RRMS"
}

variable "module_version" {
  description = "Version of the module, this should match the version in the module source path (i.e. ref=v1.2.3)"
  type        = string
  default     = null
}

locals {
  # Determine which provider to use based on whether cross-region backup is enabled
  use_cross_region = var.enable_cross_region_backup
  # Rule configurations
  backup_rules = {
    hourly = {
      enabled                      = var.hourly_retention_days > 0
      rule_name                    = "hourly-ami-backup-rule"
      schedule                     = var.hourly_schedule
      retention_days               = var.hourly_retention_days
      schedule_expression_timezone = var.timezone
    },
    daily = {
      enabled                      = var.daily_retention_days > 0
      rule_name                    = "daily-ami-backup-rule"
      schedule                     = var.daily_schedule
      retention_days               = var.daily_retention_days
      schedule_expression_timezone = var.timezone
    },
    weekly = {
      enabled                      = var.weekly_retention_days > 0
      rule_name                    = "weekly-ami-backup-rule"
      schedule                     = var.weekly_schedule
      retention_days               = var.weekly_retention_days
      schedule_expression_timezone = var.timezone
    },
    monthly = {
      enabled                      = var.monthly_retention_days > 0
      rule_name                    = "monthly-ami-backup-rule"
      schedule                     = var.monthly_schedule
      retention_days               = var.monthly_retention_days
      schedule_expression_timezone = var.timezone
    },
    yearly = {
      enabled                      = var.yearly_retention_days > 0
      rule_name                    = "yearly-ami-backup-rule"
      schedule                     = var.yearly_schedule
      retention_days               = var.yearly_retention_days
      schedule_expression_timezone = var.timezone
    }
  }

  # Filter out disabled rules
  enabled_rules = {
    for k, v in local.backup_rules : k => v if v.enabled
  }

}

