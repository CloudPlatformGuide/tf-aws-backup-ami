################################################################################
# Outputs
################################################################################

output "cross_region_backup_vault_arn" {
  description = "ARN of the cross region backup vault"
  value       = local.use_cross_region ? "arn:aws:backup:${var.backup_vault_cross_region}:${data.aws_caller_identity.current.account_id}:backup-vault:${var.backup_vault_name}" : null
}

output "backup_plan_id" {
  description = "ID of the backup plan"
  value       = aws_backup_plan.ami_backup_plan.id
}

output "backup_plan_arn" {
  description = "ARN of the backup plan"
  value       = aws_backup_plan.ami_backup_plan.arn
}

output "backup_selection_id" {
  description = "ID of the backup selection"
  value       = aws_backup_selection.ami_selection.id
}

output "backup_role_arn" {
  description = "ARN of the IAM role for AWS Backup"
  value       = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.backup_iam_role_name}"
}

output "current_number_of_recovery_points" {
  description = "Current number of recovery points in the backup vault"
  value       = data.aws_backup_vault.backup.recovery_points
}

output "backup_vault_arn" {
  description = "ARN of the backup vault"
  value       = data.aws_backup_vault.backup.arn
}

output "backup_valut_kms_key_used" {
  description = "KMS key used for the backup vault"
  value       = data.aws_backup_vault.backup.kms_key_arn

}