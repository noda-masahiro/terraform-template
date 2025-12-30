# Backend Configuration for Common Environment
# This file configures the S3 backend for storing Terraform state

terraform {
  backend "s3" {
    bucket         = "cmn-project-tfstate"
    key            = "terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "cmn-project-tfstate-lock"
  }
}

