# Backend Configuration for Staging Environment
# This file configures the S3 backend for storing Terraform state

terraform {
  backend "s3" {
    bucket         = "stg-project-tfstate"
    key            = "terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "stg-project-tfstate-lock"
  }
}
