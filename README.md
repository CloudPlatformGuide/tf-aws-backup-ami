# AWS Backup Module for AMIs

A Terraform module for creating and managing AWS Backup plans specifically for EC2 instances and their AMIs, with support for multiple backup schedules and cross-region backup capabilities.

## Features

- Multiple backup frequency options:
  - Hourly backups for short-term recovery points
  - Daily backups for operational recovery
  - Weekly backups for medium-term recovery
  - Monthly backups for compliance and reporting
  - Yearly backups for long-term archiving
- Tag-based resource selection for targeted backups
- Configurable backup scheduling via CRON expressions
- Flexible retention policies
- Cross-region backup support for disaster recovery scenarios
- Proper IAM permissions configuration

## Architecture

![AWS Backup AMI Module Architecture](./architecture-diagram.png)

## Usage

### Basic Usage (Same Region)

```hcl
module "ami_backups" {
  source = "git::https://github.com/YOUR-ORG/terraform-aws-backup-ami.git?ref=v1.0.0"

  providers = {
    aws.primary       = aws
    aws.backup_region = aws
  }

  # Configure backup schedules
  hourly_retention_days  = 1     # Keep hourly backups for 1 day
  daily_retention_days   = 7     # Keep daily backups for 7 days
  weekly_retention_days  = 30    # Keep weekly backups for 30 days
  monthly_retention_days = 90    # Keep monthly backups for 90 days
  yearly_retention_days  = 365   # Keep yearly backups for 365 days

  # Tag-based selection
  target_tag_key    = "Backup"
  target_tag_value  = "true"
}
```

### Cross-Region Backup

```hcl
module "ami_backups" {
  source = "git::https://github.com/YOUR-ORG/terraform-aws-backup-ami.git?ref=v1.0.0"

  providers = {
    aws.primary       = aws
    aws.backup_region = aws.dr_region
  }

  # Enable cross-region backup
  enable_cross_region_backup = true
  backup_vault_region       = "us-west-2"
  backup_vault_name         = "ami-dr-vault"

  # Configure backup schedules (only enabling selected frequencies)
  hourly_retention_days  = 0     # Disabled
  daily_retention_days   = 7     # Enabled
  weekly_retention_days  = 30    # Enabled
  monthly_retention_days = 90    # Enabled
  yearly_retention_days  = 0     # Disabled
}
```

### Root Module Provider Configuration

```hcl
terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0.0"
    }
  }
}

# Primary region provider
provider "aws" {
  region = "us-east-1"
}

# DR region provider for backup vault
provider "aws" {
  alias  = "dr_region"
  region = "us-west-2"
}
```

## Backup Schedules and CRON Expressions

### Understanding CRON Expressions

AWS Backup uses CRON expressions to define backup schedules. AWS CRON expressions have 6 required fields:

```
cron(minutes hours day-of-month month day-of-week year)
```

| Field        | Values          | Wildcards      |
| ------------ | --------------- | -------------- |
| Minutes      | 0-59            | , - \* /       |
| Hours        | 0-23            | , - \* /       |
| Day-of-month | 1-31            | , - \* ? / L W |
| Month        | 1-12 or JAN-DEC | , - \* /       |
| Day-of-week  | 1-7 or SUN-SAT  | , - \* ? L #   |
| Year         | 1970-2199       | , - \* /       |

**Note:** The `?` wildcard can only be used in either the day-of-month or day-of-week field.

### Default Schedules

The module provides the following default schedules:

| Frequency | Default CRON Expression | Description                             |
| --------- | ----------------------- | --------------------------------------- |
| Hourly    | `cron(0 * * * ? *)`     | At minute 0 of every hour               |
| Daily     | `cron(0 1 * * ? *)`     | At 1:00 AM UTC, every day               |
| Weekly    | `cron(0 2 ? * SAT *)`   | At 2:00 AM UTC, every Saturday          |
| Monthly   | `cron(0 3 1 * ? *)`     | At 3:00 AM UTC, on the 1st of the month |
| Yearly    | `cron(0 4 1 1 ? *)`     | At 4:00 AM UTC, on January 1st          |

### Customizing Schedules

You can customize any of these schedules by setting the corresponding variable:

```hcl
module "ami_backups" {
  # ...

  # Custom schedules
  hourly_schedule  = "cron(30 * * * ? *)"     # 30 minutes past every hour
  daily_schedule   = "cron(0 23 * * ? *)"     # 11:00 PM every day
  weekly_schedule  = "cron(0 2 ? * SUN *)"    # 2:00 AM every Sunday
  monthly_schedule = "cron(0 3 15 * ? *)"     # 3:00 AM on the 15th of each month
  yearly_schedule  = "cron(0 4 1 7 ? *)"      # 4:00 AM on July 1st
}
```

### Disabling Specific Backup Frequencies

To disable a specific backup frequency, set its retention days to 0:

```hcl
module "ami_backups" {
  # ...

  # Only enable daily and monthly backups
  hourly_retention_days  = 0     # Disabled
  daily_retention_days   = 7     # Enabled
  weekly_retention_days  = 0     # Disabled
  monthly_retention_days = 90    # Enabled
  yearly_retention_days  = 0     # Disabled
}
```

## Requirements

| Name      | Version  |
| --------- | -------- |
| terraform | >= 1.0.0 |
| aws       | >= 4.0.0 |

## Providers

| Name              | Version  |
| ----------------- | -------- |
| aws.primary       | >= 4.0.0 |
| aws.backup_region | >= 4.0.0 |

## Inputs

### Backup Schedule Variables

| Name                   | Description                                                    | Type     | Default                 | Required |
| ---------------------- | -------------------------------------------------------------- | -------- | ----------------------- | :------: |
| hourly_retention_days  | Number of days to retain hourly backups (set to 0 to disable)  | `number` | `1`                     |    no    |
| daily_retention_days   | Number of days to retain daily backups (set to 0 to disable)   | `number` | `7`                     |    no    |
| weekly_retention_days  | Number of days to retain weekly backups (set to 0 to disable)  | `number` | `30`                    |    no    |
| monthly_retention_days | Number of days to retain monthly backups (set to 0 to disable) | `number` | `90`                    |    no    |
| yearly_retention_days  | Number of days to retain yearly backups (set to 0 to disable)  | `number` | `365`                   |    no    |
| hourly_schedule        | CRON expression for hourly backup schedule                     | `string` | `"cron(0 * * * ? *)"`   |    no    |
| daily_schedule         | CRON expression for daily backup schedule                      | `string` | `"cron(0 1 * * ? *)"`   |    no    |
| weekly_schedule        | CRON expression for weekly backup schedule                     | `string` | `"cron(0 2 ? * SAT *)"` |    no    |
| monthly_schedule       | CRON expression for monthly backup schedule                    | `string` | `"cron(0 3 1 * ? *)"`   |    no    |
| yearly_schedule        | CRON expression for yearly backup schedule                     | `string` | `"cron(0 4 1 1 ? *)"`   |    no    |

### Resource Selection Variables

| Name             | Description                                | Type     | Default    | Required |
| ---------------- | ------------------------------------------ | -------- | ---------- | :------: |
| target_tag_key   | Tag key to identify resources for backup   | `string` | `"Backup"` |    no    |
| target_tag_value | Tag value to identify resources for backup | `string` | `"true"`   |    no    |

### Backup Vault Variables

| Name                       | Description                                           | Type     | Default              | Required |
| -------------------------- | ----------------------------------------------------- | -------- | -------------------- | :------: |
| backup_vault_name          | Name of the backup vault                              | `string` | `"ami-backup-vault"` |    no    |
| backup_vault_region        | Region for the backup vault (for cross-region backup) | `string` | `null`               |    no    |
| enable_cross_region_backup | Whether to enable cross-region backup                 | `bool`   | `false`              |    no    |

### Other Variables

| Name             | Description                                         | Type     | Default             | Required |
| ---------------- | --------------------------------------------------- | -------- | ------------------- | :------: |
| backup_plan_name | Name for the backup plan                            | `string` | `"ami-backup-plan"` |    no    |
| copy_tags        | Whether to copy tags from source resource to backup | `bool`   | `true`              |    no    |

## Outputs

| Name                 | Description                        |
| -------------------- | ---------------------------------- |
| backup_vault_arn     | ARN of the backup vault            |
| backup_vault_id      | ID of the backup vault             |
| backup_vault_region  | Region of the backup vault         |
| backup_plan_id       | ID of the backup plan              |
| backup_plan_arn      | ARN of the backup plan             |
| backup_selection_id  | ID of the backup selection         |
| backup_role_arn      | ARN of the IAM role for AWS Backup |
| enabled_backup_rules | List of enabled backup rules       |

## Notes

- When backing up with an AMI, all attached EBS volumes are automatically included in the backup.
- The module creates the necessary IAM role with appropriate permissions for AWS Backup operations.
- For cross-region backups, ensure your AWS account has appropriate service limits in both regions.
- Be cautious with hourly backups as they can increase storage costs significantly.

## License

MIT

## Versioning

This module follows Semantic Versioning 2.0.0. Releases are tagged in Git and can be referenced as:

```hcl
module "aws_backup_ami" {
  source = "git::https://github.com/redrivertech/terraform-aws-backup-ami.git?ref=v1.0.0"
  # ...
}
```

For a full list of releases, see the [tags on this repository](https://github.com/redriver/terraform-aws-backup-ami/tags).
