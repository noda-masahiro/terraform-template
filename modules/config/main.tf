# Config Module - Multi-region AWS Config setup
# This module accepts providers from the parent module

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# 主要リージョンではGlobalリソースの監視をOnにする
# https://aws.amazon.com/jp/blogs/news/aws-config-best-practices/

# また全リージョンで全ルールを有効化しているがコストが嵩むため、必要なルールだけに絞ることを検討
resource "aws_config_configuration_recorder" "main" {
  name     = "${var.name_prefix}-config-recorder"
  role_arn = var.config_role_arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = var.is_main_region ? true : false
  }
}

resource "aws_config_configuration_recorder_status" "main" {
  name       = aws_config_configuration_recorder.main.name
  is_enabled = true
  depends_on = [aws_config_delivery_channel.main]
}

resource "aws_config_delivery_channel" "main" {
  name           = "${var.name_prefix}-config-delivery-channel"
  s3_bucket_name = var.config_s3_bucket_name
  s3_key_prefix  = "config"
  depends_on     = [aws_config_configuration_recorder.main]
}
