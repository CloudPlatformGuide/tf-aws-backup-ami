provider "aws" {
  alias = "primary"
  region = "us-east-1"
  
}

provider "aws" {
  alias  = "backup_region"
  region = "us-east-2"
}


module "ami_backups" {
  source = "../"
  
  # Provider configuration
  providers = {
    aws.primary     = aws.primary
    aws.secondary = aws.backup_region
  }
  
  # Enable cross-region backup
   enable_cross_region_backup = true
  
}