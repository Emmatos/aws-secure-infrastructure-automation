
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "AWS-Secure-Infrastructure-Automation"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}