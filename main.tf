################################################################################
# Providers
################################################################################

# Default provider for primary region resources
provider "aws" {
  alias = "primary"
}

# Provider for backup vault region (if different from primary)
provider "aws" {
  alias  = "backup_region"
  region = var.backup_vault_region
}

################################################################################
# AWS Backup Vault
################################################################################

resource "aws_backup_vault" "ami_vault_primary" {
  count = local.use_cross_region ? 0 : 1
  
  provider = aws.primary
  name     = var.backup_vault_name
  
  tags = {
    Name = var.backup_vault_name
  }
}

resource "aws_backup_vault" "ami_vault_cross_region" {
  count = local.use_cross_region ? 1 : 0
  
  provider = aws.backup_region
  name     = var.backup_vault_name
  
  tags = {
    Name = var.backup_vault_name
    CrossRegionBackup = "true"
  }
}

################################################################################
# AWS Backup Plan
################################################################################

resource "aws_backup_plan" "ami_backup_plan" {
  provider = aws.primary
  name     = var.backup_plan_name

  rule {
    rule_name         = "ami-backup-rule"
    target_vault_name = local.use_cross_region ? aws_backup_vault.ami_vault_cross_region[0].name : aws_backup_vault.ami_vault_primary[0].name
    schedule          = var.backup_schedule
    
    lifecycle {
      delete_after = var.retention_days
    }

    dynamic "copy_action" {
      for_each = local.use_cross_region ? [1] : []
      
      content {
        destination_vault_arn = aws_backup_vault.ami_vault_cross_region[0].arn
      }
    }
  }

  tags = {
    Name = var.backup_plan_name
  }
}

################################################################################
# AWS Backup Selection
################################################################################

resource "aws_backup_selection" "ami_selection" {
  provider     = aws.primary
  name         = "ami-backup-selection"
  iam_role_arn = aws_iam_role.backup_role.arn
  plan_id      = aws_backup_plan.ami_backup_plan.id

  selection_tag {
    type  = "STRINGEQUALS"
    key   = var.target_tag_key
    value = var.target_tag_value
  }
}

################################################################################
# IAM Role for AWS Backup
################################################################################

resource "aws_iam_role" "backup_role" {
  provider = aws.primary
  name     = "aws-backup-ami-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup_policy" {
  provider   = aws.primary
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}

resource "aws_iam_role_policy" "ami_backup_policy" {
  provider = aws.primary
  name     = "ami-backup-policy"
  role     = aws_iam_role.backup_role.id
  policy   = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:CreateImage",
          "ec2:DescribeImages",
          "ec2:DescribeInstances",
          "ec2:DescribeSnapshotAttribute",
          "ec2:DescribeSnapshots",
          "ec2:DescribeVolumeAttribute",
          "ec2:DescribeVolumeStatus",
          "ec2:DescribeVolumes",
          "tag:GetResources"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:CreateTags"
        ]
        Resource = [
          "arn:aws:ec2:*::image/*",
          "arn:aws:ec2:*::snapshot/*"
        ]
      }
    ]
  })
}

# Add cross-region backup permissions if enabled
resource "aws_iam_role_policy" "cross_region_backup_policy" {
  count    = local.use_cross_region ? 1 : 0
  provider = aws.primary
  name     = "cross-region-backup-policy"
  role     = aws_iam_role.backup_role.id
  policy   = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "backup:CopyIntoBackupVault"
        ]
        Resource = "*"
      }
    ]
  })
}
