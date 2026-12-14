
variable "aws_region" {
  description = "AWS region for the development environment"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the development VPC"
  type        = string
  default     = "10.20.0.0/16"
}
variable "github_repository" {
  description = "GitHub repository allowed to authenticate with AWS"
  type        = string
  default     = "Emmatos/aws-secure-infrastructure-automation"
}

variable "github_branch" {
  description = "Git branch allowed to authenticate with AWS"
  type        = string
  default     = "main"
}