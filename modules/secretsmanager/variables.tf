# SecretsManager Module Variables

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

variable "secrets" {
  description = "List of secrets to create"
  type = list(object({
    name        = string
    tag_name    = string
    description = optional(string, "")
    tags        = optional(map(string), {})
  }))
  default = []
}
