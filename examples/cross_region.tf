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