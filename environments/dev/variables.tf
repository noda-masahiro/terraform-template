# Dev Environment Variables

variable "env" {
  description = "Environment name (cmn, dev, stg, prd)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "az" {
  description = "availability zone"
  type        = list(string)
  default = [
    "ap-northeast-1a",
    "ap-northeast-1c",
    "ap-northeast-1d",
  ]
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}

# VPC Configuration Variables
variable "vpc_id" {
  description = "VPC CIDR block"
  type        = string
  default     = "vpc-079aa10d3d86dedb5"
}

variable "vpc_cidr_block" {
  description = "VPC CIDR block"
  type        = string
  default     = "172.31.0.0/16"
}

variable "public_subnets" {
  description = <<EOT
  public subnet に関するパラメータを指定する。
  - cidr_block: サブネットの CIDR ブロック
  - az: サブネットの Availability Zone
EOT
  type = list(object({
    cidr_block = string
    az         = string
  }))
  default = [
    { cidr_block = "172.31.1.0/24", az = "ap-northeast-1a" },
    { cidr_block = "172.31.2.0/24", az = "ap-northeast-1c" },
    { cidr_block = "172.31.3.0/24", az = "ap-northeast-1d" },
  ]
}

variable "protected_subnets" {
  description = <<EOT
  protected subnet に関するパラメータを指定する。
  - cidr_block: サブネットの CIDR ブロック
  - az: サブネットの Availability Zone
EOT
  type = list(object({
    cidr_block = string
    az         = string
  }))
  default = [
    { cidr_block = "172.31.4.0/24", az = "ap-northeast-1a" },
    { cidr_block = "172.31.5.0/24", az = "ap-northeast-1c" },
    { cidr_block = "172.31.6.0/24", az = "ap-northeast-1d" },
  ]
}

variable "private_subnets" {
  description = <<EOT
  private subnet に関するパラメータを指定する。
  - cidr_block: サブネットの CIDR ブロック
  - az: サブネットの Availability Zone
EOT
  type = list(object({
    cidr_block = string
    az         = string
  }))
  default = [
    { cidr_block = "172.31.7.0/24", az = "ap-northeast-1a" },
    { cidr_block = "172.31.8.0/24", az = "ap-northeast-1c" },
    { cidr_block = "172.31.9.0/24", az = "ap-northeast-1d" },
  ]
}

# CloudFront Variables
variable "cdn_host_name" {
  description = <<EOT
Route53のパブリックドメインレコードとして登録するホスト名の「.sample-project.jp」より前の箇所を指定する。
EOT
  type        = string
  default     = "static-dev"
}

# RDS Variables
variable "rds_master_password" {
  description = "Master password for RDS cluster"
  type        = string
  default     = "project"
}

variable "rds_kms_key_id" {
  description = "KMS key ID for RDS cluster encryption"
  type        = string
  default     = "arn:aws:kms:ap-northeast-1:112233456789:key/42bb41a2-dacb-45c7-8f99-3e21db0dd05b"
}
