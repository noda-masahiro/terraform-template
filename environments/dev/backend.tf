# Backend Configuration for Development Environment
# This file configures the S3 backend for storing Terraform state

terraform {
  backend "s3" {
    bucket         = "dev-project-tfstate"
    key            = "terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "dev-project-tfstate-lock"
  }
}
