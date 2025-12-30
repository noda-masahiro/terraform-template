# Terraform configuration
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Provider configuration
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Env     = var.env
      Project = local.project_name
    }
  }
}

provider "aws" {
  region = "us-east-1"
  alias  = "virginia"
}
