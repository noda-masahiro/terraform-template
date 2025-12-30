variable "is_main_region" {
  type        = bool
  description = "メインリージョンでのみGlobalリソース監視を行うように制御するための変数"
}

variable "env" {
  description = "environment"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "name_prefix" {
  description = "Name prefix for resources"
  type        = string
}

variable "config_role_arn" {
  description = "ARN of the Config IAM role"
  type        = string
}

variable "config_s3_bucket_name" {
  description = "Name of the S3 bucket for Config logs"
  type        = string
}
