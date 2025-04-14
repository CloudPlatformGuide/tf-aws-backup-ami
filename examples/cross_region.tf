provider "aws" {
  alias  = "primary"
  region = "us-east-1"

}

provider "aws" {
  alias  = "backup_region"
  region = "us-east-1"
}


module "ami_backups" {
  source = "../"
  # Enable cross-region backup
  enable_cross_region_backup = true
  backup_vault_cross_region  = "us-east-2" # Assuming primary is in a different region
  module_version             = "v1.0.0"
  backup_vault_name          = "rrms-ami-backup-vault"
}