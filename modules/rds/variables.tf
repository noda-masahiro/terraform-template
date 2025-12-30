variable "env" {
  description = "Environment name (e.g. dev, stg, prd)"
  type        = string
}

variable "name_prefix" {
  description = "Name prefix for resources"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}

variable "cluster_identifier" {
  description = "RDS cluster identifier"
  type        = string
}

variable "instance_identifier" {
  description = "RDS instance identifier"
  type        = string
}

variable "engine" {
  description = "RDS engine"
  type        = string
  default     = "aurora-postgresql"
}

variable "engine_version" {
  description = "RDS engine version"
  type        = string
  default     = "16.4"
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "project"
}

variable "master_username" {
  description = "Master username"
  type        = string
  default     = "project"
}

variable "master_password" {
  description = "Master password"
  type        = string
}

variable "subnet_group_name" {
  description = "DB subnet group name"
  type        = string
}

variable "vpc_security_group_ids" {
  description = "List of VPC security group IDs"
  type        = list(string)
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
}

variable "monitoring_role_arn" {
  description = "IAM role ARN for enhanced monitoring"
  type        = string
  default     = null
}

variable "log_exports" {
  description = "List of log types to export to CloudWatch"
  type        = list(string)
  default     = ["postgresql"]
}

variable "backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "serverlessv2_min_capacity" {
  description = "Serverless v2 min capacity"
  type        = number
  default     = 0.5
}

variable "serverlessv2_max_capacity" {
  description = "Serverless v2 max capacity"
  type        = number
  default     = 4
}

variable "instance_class" {
  description = "Instance class for cluster instance"
  type        = string
  default     = "db.serverless"
}

variable "db_parameter_group_name" {
  description = "DB parameter group name for instance"
  type        = string
  default     = "default.aurora-postgresql16"
}

variable "cluster_parameters" {
  description = "List of parameters for cluster parameter group"
  type = list(object({
    name  = string
    value = string
  }))
  default = [
    { name = "log_min_duration_statement", value = "5000" },
    { name = "log_min_messages", value = "error" },
    { name = "log_connections", value = "1" },
    { name = "log_disconnections", value = "1" },
    { name = "log_error_verbosity", value = "verbose" },
    { name = "timezone", value = "Asia/Tokyo" }
  ]
}
