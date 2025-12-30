# IAM Module Variables

variable "env" {
  description = "Environment name"
  type        = string
}

variable "name_prefix" {
  description = "Name prefix"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "roles" {
  description = "List of IAM roles to create (with inline policies)"
  type = list(object({
    name               = string
    assume_role_policy = string
    tags               = optional(map(string), {})
    inline_policies = optional(list(object({
      name   = string
      policy = string
    })), [])
  }))
  default = []
}

variable "custom_policies" {
  description = "List of custom IAM policies to create"
  type = list(object({
    name   = string
    policy = string
    tags   = optional(map(string), {})
  }))
  default = []
}

variable "policy_attachments" {
  description = "List of role-policy attachments"
  type = list(object({
    role        = string
    policy_name = optional(string)
  }))
  default = []
}

variable "managed_policy_attachments" {
  description = "List of role-policy attachments"
  type = list(object({
    role       = string
    policy_arn = optional(string)
  }))
  default = []
}
