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
  default     = "cron(0 * * * ? *)" # Default: At the top of every hour
}

variable "daily_schedule" {
  description = "CRON expression for daily backup schedule"
  type        = string
  default     = "cron(0 1 * * ? *)" # Default: 1 AM daily
}

variable "weekly_schedule" {
  description = "CRON expression for weekly backup schedule"
  type        = string
  default     = "cron(0 2 ? * SAT *)" # Default: 2 AM every Saturday
}

variable "monthly_schedule" {
  description = "CRON expression for monthly backup schedule"
  type        = string
  default     = "cron(0 3 1 * ? *)" # Default: 3 AM on the 1st of each month
}

variable "yearly_schedule" {
  description = "CRON expression for yearly backup schedule"
  type        = string
  default     = "cron(0 4 1 1 ? *)" # Default: 4 AM on January 1st
}

variable "target_tag_key" {
  description = "Tag key to identify resources for backup"
  type        = string
  default     = "RRMS-Backup"
}

variable "target_tag_value" {
  description = "Tag value to identify resources for backup"
  type        = string
  default     = "true"
}

variable "backup_vault_name" {
  description = "Name of the backup vault"
  type        = string
  default     = "ami-backup-vault"
}

variable "backup_vault_region" {
  description = "Region for the backup vault (for cross-region backup)"
  type        = string
  default     = null # Defaults to same region as primary resources
}

variable "enable_cross_region_backup" {
  description = "Whether to enable cross-region backup"
  type        = bool
  default     = false
}

variable "retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 30
}

variable "copy_tags" {
  description = "Whether to copy tags from source resource to backup"
  type        = bool
  default     = true
}

variable "backup_plan_name" {
  description = "Name for the backup plan"
  type        = string
  default     = "RRMS-ami-backup-plan"
}

variable "prefix" {
  description = "Prefix for resources"
  type        = string
  default     = "RRMS"
}

locals {
  # Determine which provider to use based on whether cross-region backup is enabled
  use_cross_region = var.enable_cross_region_backup && var.backup_vault_region != null
    # Rule configurations
  backup_rules = {
        hourly = {
      enabled           = var.hourly_retention_days > 0
      rule_name         = "hourly-ami-backup-rule"
      schedule          = var.hourly_schedule
      retention_days    = var.hourly_retention_days
    },
    daily = {
      enabled           = var.daily_retention_days > 0
      rule_name         = "daily-ami-backup-rule"
      schedule          = var.daily_schedule
      retention_days    = var.daily_retention_days
    },
    weekly = {
      enabled           = var.weekly_retention_days > 0
      rule_name         = "weekly-ami-backup-rule" 
      schedule          = var.weekly_schedule
      retention_days    = var.weekly_retention_days
    },
    monthly = {
      enabled           = var.monthly_retention_days > 0
      rule_name         = "monthly-ami-backup-rule"
      schedule          = var.monthly_schedule
      retention_days    = var.monthly_retention_days
    },
    yearly = {
      enabled           = var.yearly_retention_days > 0
      rule_name         = "yearly-ami-backup-rule"
      schedule          = var.yearly_schedule
      retention_days    = var.yearly_retention_days
    }
  }
  
  # Filter out disabled rules
  enabled_rules = {
    for k, v in local.backup_rules : k => v if v.enabled
  }
  

}

