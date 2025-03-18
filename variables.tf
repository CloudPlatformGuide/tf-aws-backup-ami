################################################################################
# Variables
################################################################################

variable "backup_schedule" {
  description = "CRON expression for backup schedule"
  type        = string
  default     = "cron(0 12 * * ? *)" # Default: noon every day
}

variable "target_tag_key" {
  description = "Tag key to identify resources for backup"
  type        = string
  default     = "Backup"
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
  default     = null # Default to same region as primary resources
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
  default     = "ami-backup-plan"
}

locals {
  # Determine which provider to use based on whether cross-region backup is enabled
  use_cross_region = var.enable_cross_region_backup && var.backup_vault_region != null
}