# VPC Module Variables

variable "env" {
  description = "Environment name"
  type        = string
}

variable "name_prefix" {
  description = "Name prefix"
  type        = string
}

variable "vpc_cidr_block" {
  description = "VPC CIDR block"
  type        = string
}

variable "public_subnets" {
  description = <<EOT
  Public subnet configurations.
  - cidr_block: Subnet CIDR block
  - az: Availability Zone
EOT
  type = list(object({
    cidr_block = string
    az         = string
  }))
}

variable "private_subnets" {
  description = <<EOT
  Private subnet configurations.
  - cidr_block: Subnet CIDR block
  - az: Availability Zone
EOT
  type = list(object({
    cidr_block = string
    az         = string
  }))
}

variable "protected_subnets" {
  description = <<EOT
  Protected subnet configurations (for databases).
  - cidr_block: Subnet CIDR block
  - az: Availability Zone
EOT
  type = list(object({
    cidr_block = string
    az         = string
  }))
}

variable "flow_log_s3_bucket_arn" {
  description = "S3 bucket ARN for flow logs"
  type        = string
  default     = null
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "vpc_endpoint_security_group_id" {
  description = "Security group ID for VPC endpoints"
  type        = string
  default     = null
}

variable "ses_vpc_endpoint_security_group_id" {
  description = "Security group ID for SES VPC endpoint"
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
