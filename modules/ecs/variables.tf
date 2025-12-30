# ECS Module Variables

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

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "app_env" {
  description = "Application environment"
  type        = string
  default     = "prod"
}

variable "external_task_definition_management" {
  description = "Whether task definitions are managed externally (e.g., by GitHub Actions)"
  type        = bool
  default     = false
}

variable "services" {
  description = "List of ECS services to create"
  type = list(object({
    name               = string
    cpu                = number
    memory             = number
    desired_count      = number
    container_port     = number
    image              = string
    target_group_arn   = string
    security_group_ids = list(string)
    subnet_ids         = list(string)
    execution_role_arn = string
    task_role_arn      = string
    environment_variables = optional(list(object({
      name  = string
      value = string
    })), [])
    secrets = optional(list(object({
      name       = string
      value_from = string
    })), [])
    log_group_name = string
    tags           = optional(map(string), {})
  }))
  default = []
}
