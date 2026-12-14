
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "telco-secure-dev-vpc"
    Environment = "dev"
    Purpose     = "Secure-Infrastructure-Automation"
  }
}
