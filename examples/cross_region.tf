provider "aws" {
  region = "us-east-1"
}



module "ami_backups_single_use" {
  source = "../"
  # Enable cross-region backup
  enable_cross_region_backup = true
  create_new_iam_resources   = true
  backup_vault_cross_region  = "us-east-2" # Assuming primary is in a different region
  module_version             = "v1.0.0"
  backup_vault_name          = "rrms-ami-backup-vault"
}