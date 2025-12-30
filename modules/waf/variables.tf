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

variable "rules" {
  description = "List of AWS WAF managed rules"
  type = list(object({
    name                       = string
    priority                   = number
    cloudwatch_metrics_enabled = bool
    sampled_requests_enabled   = bool
  }))
  default = []
}

variable "alb_arns" {
  description = "List of ALB ARNs to associate with this WAF ACL"
  type        = list(string)
  default     = []
}

variable "log_group_arn" {
  description = "CloudWatch Log Group ARN for WAF logging"
  type        = string
  default     = null
}
