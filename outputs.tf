################################################################################
# Outputs
################################################################################

output "cross_region_backup_vault_arn" {
  description = "ARN of the cross region backup vault"
  value       = local.use_cross_region ? aws_backup_vault.ami_vault_cross_region[0].arn : null
}

output "cross_region_backup_vault_id" {
  description = "ID of the cross region backup vault"
  value       = local.use_cross_region ? aws_backup_vault.ami_vault_cross_region[0].id : null
}


output "backup_vault_arn" {
  description = "ARN of the primary backup vault"
  value       = aws_backup_vault.ami_vault_primary.arn
}

output "backup_vault_id" {
  description = "ID of the backup vault"
  value       = aws_backup_vault.ami_vault_primary.id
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
  value       = aws_iam_role.backup_role.arn
}
