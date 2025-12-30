# CloudWatch Module Variables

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

variable "log_groups" {
  description = "List of CloudWatch log groups to create"
  type = list(object({
    name              = string
    retention_in_days = optional(number, 30)
    tags              = optional(map(string), {})
  }))
  default = []
}

# CloudWatch Alarms
variable "create_cloudwatch_alarms" {
  description = "Create CloudWatch alarms"
  type        = bool
  default     = false
}

variable "alarms" {
  description = "Map of CloudWatch alarms to create"
  type = map(object({
    alarm_name                = string
    comparison_operator       = string
    evaluation_periods        = number
    metric_name               = string
    namespace                 = string
    period                    = number
    statistic                 = string
    threshold                 = number
    alarm_description         = string
    alarm_actions             = list(string)
    ok_actions                = list(string)
    insufficient_data_actions = list(string)
  }))
  default = {}
}
