# Security Group Module Variables

variable "env" {
  description = "Environment name"
  type        = string
}

variable "name_prefix" {
  description = "Name prefix for security groups"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "VPC ID for security groups"
  type        = string
}

variable "vpc_cidr_block" {
  description = "VPC CIDR block"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "s3_prefix_list_id" {
  description = "S3 prefix list ID for egress rules"
  type        = string
  default     = null
}

# Enable flags for different security groups
variable "enable_vpc_endpoint_sg" {
  description = "Enable VPC endpoint security groups"
  type        = bool
  default     = true
}

variable "enable_ses_vpc_endpoint_sg" {
  description = "Enable SES VPC endpoint security groups"
  type        = bool
  default     = true
}

variable "enable_db_client_sg" {
  description = "Enable DB client security groups"
  type        = bool
  default     = true
}

variable "enable_postgresql_sg" {
  description = "Enable PostgreSQL RDS security groups"
  type        = bool
  default     = true
}

variable "enable_admin_alb_sg" {
  description = "Enable Admin ALB security groups"
  type        = bool
  default     = true
}

variable "enable_user_alb_sg" {
  description = "Enable User ALB security groups"
  type        = bool
  default     = true
}

variable "enable_admin_ecs_sg" {
  description = "Enable Admin ECS security groups"
  type        = bool
  default     = true
}

variable "enable_user_ecs_sg" {
  description = "Enable User ECS security groups"
  type        = bool
  default     = true
}
