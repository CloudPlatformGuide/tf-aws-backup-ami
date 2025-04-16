# AWS Backup Module for AMIs

A Terraform module for creating and managing AWS Backup plans specifically for EC2 instances and their AMIs (includes snapshots of attached EBS Volumes) with support for multiple backup schedules (hourly, daily, weekly, monthly and yearly) and cross-region backup capabilities.

## AWS MSP Requirement:

This module helps achieve the following AWS Managed Service Provider (MSP) requirements:
OPS-015 - Disaster Recovery (Technical Validation):
AWS Partner must implement automated backups for all customer workloads and infrastructure against each workload's predefined recovery time objective (RTO) and recovery point objective (RPO). Evidence must include example backup jobs and recovery tests for AWS services used in customer solutions, evaluated against defined RTO and RPO.

## Red River Cloud Foundations Services:

This module is part of the Red River Cloud Foundations Services. Data Protection is listed as a core component of Cloud Foundations managed services for both AWS and Azure. It includes "Cloud backup w/regular snapshot backups for point-in-time recovery & file level restores."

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

## Requirements

- Must create a _backup vault_ in the target region before using this module. To ensure the backup vault is not accidentaly deleted, it should be created outside of this module.
- If using cross-region backup, a _backup vault_ must be created in both the deployed region and the cross-region backup region.

Note: AWS CLI command to create a backup vault:

```bash
aws backup create-backup-vault \
    --backup-vault-name "rrms-ami-backup-vault" \
    --encryption-key-arn "arn:aws:kms:region:account-id:key/key-id" \
    --tags Name="rrms-ami-backup-vault" \
    --region us-east-1
```

## Usage (see examples directory for tested examples)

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

| Frequency | Default CRON Expression | Description                                 |
| --------- | ----------------------- | ------------------------------------------- |
| Hourly    | `cron(0 * * * ? *)`     | At minute 0 of every hour                   |
| Daily     | `cron(0 1 * * ? *)`     | At 1:00 AM EST5EDT, every day               |
| Weekly    | `cron(0 2 ? * SAT *)`   | At 2:00 AM EST5EDT, every Saturday          |
| Monthly   | `cron(0 3 1 * ? *)`     | At 3:00 AM EST5EDT, on the 1st of the month |
| Yearly    | `cron(0 4 1 1 ? *)`     | At 4:00 AM EST5EDT, on January 1st          |

### Customizing Schedules

You can customize any of these schedules by setting the corresponding variable:

```hcl
module "ami_backups" {
  # ...

  # Custom schedules
    hourly_schedule  = "cron(30 * * * ? *)"     # 30 minutes past every hour (EST5EDT)
    daily_schedule   = "cron(0 3 * * ? *)"      # 3:00 AM EST5EDT every day
    weekly_schedule  = "cron(0 6 ? * SUN *)"    # 6:00 AM EST5EDT every Sunday
    monthly_schedule = "cron(0 7 15 * ? *)"     # 7:00 AM EST5EDT on the 15th of each month
    yearly_schedule  = "cron(0 8 1 7 ? *)"      # 8:00 AM EST5EDT on July 1st
  }
```

**Note:**: The timezone for the CRON expression is set to (EST5EDT)[https://en.wikipedia.org/wiki/Eastern_Time_Zone] by default. The timezone variable can be used to set a different timezone (timezone).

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

<!-- BEGIN_TF_DOCS -->

## Diagram:

![Diagram](.config/diagram.png)

## Example:

### Cross Region

```hcl
provider "aws" {
  alias = "primary"
  region = "us-east-1"

}

provider "aws" {
  alias  = "backup_region"
  region = "us-west-2"
}


module "ami_backups" {
  source = "../"

  # Provider configuration
  providers = {
    aws.primary     = aws.primary
    aws.backup_region = aws.backup_region
  }

  # Enable cross-region backup
  # enable_cross_region_backup = true
  # backup_vault_region       = "us-west-2"  # Assuming primary is in a different region

}
```

### Same Region

```hcl

```

## Inputs

| Name                                                                                                                        | Description                                                                                                      | Type          | Default                  | Required |
| --------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- | ------------- | ------------------------ | :------: |
| <a name="input_additional_recovery_point_tags"></a> [additional_recovery_point_tags](#input_additional_recovery_point_tags) | Additional tags to apply to recovery points                                                                      | `map(string)` | `{}`                     |    no    |
| <a name="input_backup_plan_name"></a> [backup_plan_name](#input_backup_plan_name)                                           | Name for the backup plan                                                                                         | `string`      | `"RRMS-ami-backup-plan"` |    no    |
| <a name="input_backup_vault_name"></a> [backup_vault_name](#input_backup_vault_name)                                        | Name of the backup vault                                                                                         | `string`      | `"ami-backup-vault"`     |    no    |
| <a name="input_backup_vault_region"></a> [backup_vault_region](#input_backup_vault_region)                                  | Region for the backup vault (for cross-region backup)                                                            | `string`      | `null`                   |    no    |
| <a name="input_copy_tags"></a> [copy_tags](#input_copy_tags)                                                                | Whether to copy tags from source resource to backup                                                              | `bool`        | `true`                   |    no    |
| <a name="input_daily_retention_days"></a> [daily_retention_days](#input_daily_retention_days)                               | Number of days to retain daily backups (set to 0 to disable)                                                     | `number`      | `7`                      |    no    |
| <a name="input_daily_schedule"></a> [daily_schedule](#input_daily_schedule)                                                 | CRON expression for daily backup schedule                                                                        | `string`      | `"cron(0 1 ? * * *)"`    |    no    |
| <a name="input_enable_cross_region_backup"></a> [enable_cross_region_backup](#input_enable_cross_region_backup)             | Whether to enable cross-region backup                                                                            | `bool`        | `false`                  |    no    |
| <a name="input_hourly_retention_days"></a> [hourly_retention_days](#input_hourly_retention_days)                            | Number of days to retain hourly backups (set to 0 to disable)                                                    | `number`      | `1`                      |    no    |
| <a name="input_hourly_schedule"></a> [hourly_schedule](#input_hourly_schedule)                                              | CRON expression for hourly backup schedule                                                                       | `string`      | `"cron(0 0/1 ? * * *)"`  |    no    |
| <a name="input_module_version"></a> [module_version](#input_module_version)                                                 | Version of the module, this should match the version in the module source path (i.e. ref=v1.2.3)                 | `string`      | `null`                   |    no    |
| <a name="input_monthly_retention_days"></a> [monthly_retention_days](#input_monthly_retention_days)                         | Number of days to retain monthly backups (set to 0 to disable)                                                   | `number`      | `90`                     |    no    |
| <a name="input_monthly_schedule"></a> [monthly_schedule](#input_monthly_schedule)                                           | CRON expression for monthly backup schedule                                                                      | `string`      | `"cron(0 3 1 * ? *)"`    |    no    |
| <a name="input_prefix"></a> [prefix](#input_prefix)                                                                         | Prefix for resources                                                                                             | `string`      | `"RRMS"`                 |    no    |
| <a name="input_retention_days"></a> [retention_days](#input_retention_days)                                                 | Number of days to retain backups                                                                                 | `number`      | `30`                     |    no    |
| <a name="input_target_tag_key"></a> [target_tag_key](#input_target_tag_key)                                                 | Tag key to identify resources for backup                                                                         | `string`      | `"RRMS-Backup"`          |    no    |
| <a name="input_target_tag_value"></a> [target_tag_value](#input_target_tag_value)                                           | Tag value to identify resources for backup                                                                       | `string`      | `"true"`                 |    no    |
| <a name="input_timezone"></a> [timezone](#input_timezone)                                                                   | Time zone for backup schedule (default is EST): See: https://en.wikipedia.org/wiki/List_of_tz_database_timezones | `string`      | `"EST5EDT"`              |    no    |
| <a name="input_weekly_retention_days"></a> [weekly_retention_days](#input_weekly_retention_days)                            | Number of days to retain weekly backups (set to 0 to disable)                                                    | `number`      | `30`                     |    no    |
| <a name="input_weekly_schedule"></a> [weekly_schedule](#input_weekly_schedule)                                              | CRON expression for weekly backup schedule                                                                       | `string`      | `"cron(0 2 ? * SAT *)"`  |    no    |
| <a name="input_yearly_retention_days"></a> [yearly_retention_days](#input_yearly_retention_days)                            | Number of days to retain yearly backups (set to 0 to disable)                                                    | `number`      | `365`                    |    no    |
| <a name="input_yearly_schedule"></a> [yearly_schedule](#input_yearly_schedule)                                              | CRON expression for yearly backup schedule                                                                       | `string`      | `"cron(0 4 1 1 ? *)"`    |    no    |

## Outputs

| Name                                                                                         | Description                        |
| -------------------------------------------------------------------------------------------- | ---------------------------------- |
| <a name="output_backup_plan_arn"></a> [backup_plan_arn](#output_backup_plan_arn)             | ARN of the backup plan             |
| <a name="output_backup_plan_id"></a> [backup_plan_id](#output_backup_plan_id)                | ID of the backup plan              |
| <a name="output_backup_role_arn"></a> [backup_role_arn](#output_backup_role_arn)             | ARN of the IAM role for AWS Backup |
| <a name="output_backup_selection_id"></a> [backup_selection_id](#output_backup_selection_id) | ID of the backup selection         |
| <a name="output_backup_vault_arn"></a> [backup_vault_arn](#output_backup_vault_arn)          | ARN of the backup vault            |
| <a name="output_backup_vault_id"></a> [backup_vault_id](#output_backup_vault_id)             | ID of the backup vault             |
| <a name="output_backup_vault_region"></a> [backup_vault_region](#output_backup_vault_region) | Region of the backup vault         |

## Resources

| Name                                                                                                                                                   | Type     |
| ------------------------------------------------------------------------------------------------------------------------------------------------------ | -------- |
| [aws_backup_plan.ami_backup_plan](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/backup_plan)                             | resource |
| [aws_backup_selection.ami_selection](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/backup_selection)                     | resource |
| [aws_backup_vault.ami_vault_cross_region](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/backup_vault)                    | resource |
| [aws_backup_vault.ami_vault_primary](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/backup_vault)                         | resource |
| [aws_iam_role.backup_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role)                                       | resource |
| [aws_iam_role_policy.ami_backup_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy)                   | resource |
| [aws_iam_role_policy.cross_region_backup_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy)          | resource |
| [aws_iam_role_policy_attachment.backup_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |

<!-- END_TF_DOCS -->

## Notes

- When backing up with an AMI, all attached EBS volumes are automatically included in the backup.
- The module creates the necessary IAM role with appropriate permissions for AWS Backup operations.
- For cross-region backups, ensure your AWS account has appropriate service limits in both regions.
- Be cautious with hourly backups as they can increase storage costs significantly.

## Versioning

This module follows Semantic versioning. Releases are tagged in Git and can be referenced as **ref=vX.X.X**

Example of using a specific version with a reference to github repo and tag

```hcl
module "aws_backup_ami" {
  source = "git::https://github.com/redrivertech/terraform-aws-backup-ami.git?ref=v1.0.0"
  # ...
}
```

For a full list of releases, see the [tags on this repository](https://github.com/redrivertech/tf-aws-backup-ami/tags).

## FAQ

1. I want to to use a different tag for hourly vs daily vs weekly backups. How can I do this?
   Currently the module only supports a single tag for all backups. This allows for simplified module code (i.e. no need to create multiple backup plans and rules). If you want to use a different tag for hourly vs daily vs weekly backups, you can create a new instance of the module for each backup plan. Just turn off the frequency in the new instance and set the tag to the desired value. This will create a new backup plan and rule for the new tag.

`### Example 1: Uses two instances of the module to create two backup plans:

```hcl
module "ami_backups_hourly_only" {
  source = "../"
  # Set the tag for hourly backups
  target_tag_key   = "Hourly-Backup"
  target_tag_value = "true"
  backup_vault_name = "rrms-backup-vault"
  daily_rentention_days = 0 # Disable daily backups
  weekly_retention_days = 0 # Disable weekly backups
  monthly_retention_days = 0 # Disable monthly backups
  yearly_retention_days = 0 # Disable yearly backups
}

module "ami_backups_daily_only" {
  source = "../"
  # Set the tag for daily backups
  target_tag_key   = "Daily-Backup"
  target_tag_value = "true"
  backup_vault_name = "rrms-backup-vault"
  hourly_retention_days  = 0 # Disable hourly backups
  weekly_retention_days = 0 # Disable weekly backups
  monthly_retention_days = 0 # Disable monthly backups
  yearly_retention_days = 0 # Disable yearly backups
}
```

#### Example 2: Uses a list of objects and the count key word on the module reference to create multiple backup plans:

    ```hcl
    variable "backup_plans" {
      type = list(object({
        name            = string
        target_tag_key  = string
        target_tag_value = string
        backup_vault_name = string
        retention_days   = number
      }))
      default = [
        {
          name            = "hourly-backup"
          target_tag_key  = "Hourly-Backup"
          target_tag_value = "true"
          backup_vault_name = "rrms-backup-vault"
          retention_days   = 1
          ...
        },
        {
          name            = "daily-backup"
          target_tag_key  = "Daily-Backup"
          target_tag_value = "true"
          backup_vault_name = "rrms-backup-vault"
          retention_days   = 7
          ....
        }
      ]
    }

    # Use the count keyword to create multiple instances of the module
    # This will create a backup plan for each item in the default values for the backup_plans list of objects

    module "ami_backups" {
      source = "../"
      count = length(var.backup_plans)
      backup_plan_name = var.backup_plans[count.index].name
      target_tag_key   = var.backup_plans[count.index].target_tag_key
      target_tag_value = var.backup_plans[count.index].target_tag_value
      backup_vault_name = var.backup_plans[count.index].backup_vault_name
      retention_days   = var.backup_plans[count.index].retention_days
      ...
    }
    ```
