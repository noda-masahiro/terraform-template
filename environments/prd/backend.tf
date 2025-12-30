# Backend Configuration for Production Environment
# This file configures the S3 backend for storing Terraform state

terraform {
  backend "s3" {
    bucket         = "prd-project-tfstate"
    key            = "terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "prd-project-tfstate-lock"
  }
}
