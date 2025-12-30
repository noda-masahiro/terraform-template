# Terraform State Management Locals for STG Environment

locals {
  project_name = "project"
  env          = "stg"

  # バケット名とテーブル名
  bucket_name = "${local.env}-${local.project_name}-tfstate"
  table_name  = "${local.env}-${local.project_name}-tfstate-lock"

  # 共通タグ
  common_tags = {
    Env     = local.env
    Project = local.project_name
  }
}
