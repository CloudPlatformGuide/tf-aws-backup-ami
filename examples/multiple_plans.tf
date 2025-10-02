# provider "aws" {
#   region = "us-east-1"
# }

# # backup config uses a list of objects to allow for multiple backup configurations
# variable "backup_config" {
#   type = list(object({
#     vault_name                     = string
#     plan_name                      = string
#     create_new_iam_resources       = bool
#     backup_iam_role_name           = string
#     prefix                         = string
#     timezone                       = string
#     copy_tags                      = bool
#     target_tag_key                 = string
#     target_tag_value               = string
#     hourly_retention_days          = number
#     daily_retention_days           = number
#     weekly_retention_days          = number
#     monthly_retention_days         = number
#     yearly_retention_days          = number
#     hourly_schedule                = string
#     daily_schedule                 = string
#     weekly_schedule                = string
#     monthly_schedule               = string
#     yearly_schedule                = string
#     additional_recovery_point_tags = map(string)
#     enable_cross_region_backup     = bool
#     vault_cross_region             = string
#   }))
#   # Default is a single object and will create a single backup plan. To create multiple backup plans, add more objects to the list in a specific organizations TFVars file.
#   default = [{
#     vault_name                     = "rrms-ami-backup-vault"
#     plan_name                      = "ContactCenter-ami-backup-plan"
#     # This will be used to create the IAM role for the backup plan
#     backup_iam_role_name = "rrms-backup-role"
#     create_new_iam_resources       = true
#     prefix                         = "ContactCenter"
#     timezone                       = "EST5EDT"
#     copy_tags                      = true
#     target_tag_key                 = "ContactCenter-Backup"
#     target_tag_value               = "true"
#     hourly_retention_days          = 1
#     daily_retention_days           = 7
#     weekly_retention_days          = 30
#     monthly_retention_days         = 90
#     yearly_retention_days          = 365
#     hourly_schedule                = "cron(0 0/1 ? * * *)" # Default: At the top of every hour
#     daily_schedule                 = "cron(0 1 ? * * *)"   # Default: 1 AM daily (1:00 AM Eastern Daylight Time  =  5:00 AM (5:00) UTC)
#     weekly_schedule                = "cron(0 2 ? * SAT *)" # Default: 2 AM every Saturday (2:00 AM (2:00) Eastern Daylight Time =  6:00 AM (6:00) UTC)
#     monthly_schedule               = "cron(0 3 1 * ? *)"   # Default: 3 AM on the 1st of each month (3:00 AM (3:00) Eastern Daylight Time =  7:00 AM (7:00) UTC)
#     yearly_schedule                = "cron(0 4 1 1 ? *)"   # Default: 4 AM on January 1st of each year (4:00 AM (4:00) Eastern Daylight Time =  8:00 AM (8:00) UTC)
#     additional_recovery_point_tags = {}
#     enable_cross_region_backup     = true
#     vault_cross_region             = "us-east-2"
#     },
#     {
#       vault_name                     = "rrms-ami-backup-vault"
#       plan_name                      = "ContactCenter-ami-backup-plan-hour-rpo"
#       # This will be used to select the IAM role for the backup plan, not create it as create_new_iam_resources is false
#       backup_iam_role_name           = "rrms-backup-role"
#       create_new_iam_resources       = false
#       prefix                         = "ContactCenter"
#       timezone                       = "EST5EDT"
#       copy_tags                      = true
#       target_tag_key                 = "ContactCenter-Backup-hour-rpo"
#       target_tag_value               = "true"
#       hourly_retention_days          = 2
#       daily_retention_days           = 0 # Disabled
#       weekly_retention_days          = 0 # Disabled
#       monthly_retention_days         = 0 # Disabled
#       yearly_retention_days          = 0 # Disabled
#       hourly_schedule                = "cron(30 0/2 ? * * *)"  # 30 minutes past every 2 hours
#       daily_schedule                 = "cron(0 1 ? * * *)"    # Default: 1 AM daily (1:00 AM Eastern Daylight Time  =  5:00 AM (5:00) UTC)
#       weekly_schedule                = "cron(0 2 ? * SAT *)"  # Default: 2 AM every Saturday (2:00 AM (2:00) Eastern Daylight Time =  6:00 AM (6:00) UTC)
#       monthly_schedule               = "cron(0 3 1 * ? *)"    # Default: 3 AM on the 1st of each month (3:00 AM (3:00) Eastern Daylight Time =  7:00 AM (7:00) UTC)
#       yearly_schedule                = "cron(0 4 1 1 ? *)"    # Default: 4 AM on January 1st of each year (4:00 AM (4:00) Eastern Daylight Time =  8:00 AM (8:00) UTC)
#       additional_recovery_point_tags = {}
#       enable_cross_region_backup     = true
#       vault_cross_region             = "us-east-2"

#     }
#   ]
# }

# module "aws_backups" {
#   count = length(var.backup_config)
#   # This module is used to create a backup plan for AMIs
#   # Local setup use: git::https://github.com/redrivertech/tf-aws-backup-ami.git?ref=v0.0.0
#   # CICD (Github Actions) use: git::ssh://git@github.com/redrivertech/tf-aws-backup-ami.git?ref=v0.0.0 <-- change to match the version you are using
#   source = "../" #"git::ssh://git@github.com/redrivertech/tf-aws-backup-ami.git?ref=v1.0.0"

#   # Module version - Why? This allows us to track which version of the module was used for each backup/restore point.
#   module_version = "v1.0.0"
#   # Enable cross-region backup
#   enable_cross_region_backup = var.backup_config[count.index].enable_cross_region_backup
#   backup_vault_cross_region  = var.backup_config[count.index].vault_cross_region

#   backup_plan_name  = var.backup_config[count.index].plan_name
#   backup_vault_name = var.backup_config[count.index].vault_name
#   # Create new IAM resources for this backup plan
#   # If false, the module will use the IAM resources created by the first backup plan
#   backup_iam_role_name = var.backup_config[count.index].backup_iam_role_name
#   create_new_iam_resources = var.backup_config[count.index].create_new_iam_resources

#   prefix            = var.backup_config[count.index].prefix

#   timezone = var.backup_config[count.index].timezone

#   copy_tags                      = var.backup_config[count.index].copy_tags
#   additional_recovery_point_tags = var.backup_config[count.index].additional_recovery_point_tags

#   # Select EC2 instances for backup using this key and value
#   target_tag_key   = var.backup_config[count.index].target_tag_key
#   target_tag_value = var.backup_config[count.index].target_tag_value

#   # Retention settings
#   hourly_retention_days  = var.backup_config[count.index].hourly_retention_days
#   daily_retention_days   = var.backup_config[count.index].daily_retention_days
#   weekly_retention_days  = var.backup_config[count.index].weekly_retention_days
#   monthly_retention_days = var.backup_config[count.index].monthly_retention_days
#   yearly_retention_days  = var.backup_config[count.index].yearly_retention_days

#   # Schedule settings
#   hourly_schedule  = var.backup_config[count.index].hourly_schedule
#   daily_schedule   = var.backup_config[count.index].daily_schedule
#   weekly_schedule  = var.backup_config[count.index].weekly_schedule
#   monthly_schedule = var.backup_config[count.index].monthly_schedule
#   yearly_schedule  = var.backup_config[count.index].yearly_schedule
# }
