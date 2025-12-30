# S3 Module Variables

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

variable "bucket_name" {
  description = "Bucket name"
  type        = string
}

variable "bucket_versioning" {
  description = "Enable versioning for bucket"
  type        = bool
  default     = true
}

variable "enable_lifecycle_rules" {
  description = "Enable lifecycle rules for bucket"
  type        = bool
  default     = false
}

variable "bucket_lifecycle_rules" {
  description = "Lifecycle rules for bucket"
  type = list(object({
    id      = string
    enabled = bool
    filter = object({
      prefix = optional(string, "")
    })
    expiration = optional(object({
      days = number
    }))
    expired_object_delete_marker = optional(bool, false)
    noncurrent_version_expiration = optional(object({
      noncurrent_days = number
    }))
  }))
  default = [
    {
      id      = "object-retention"
      enabled = true
      filter = {
        prefix = ""
      }
      expiration = {
        days = 365
      }
      expired_object_delete_marker = true
      noncurrent_version_expiration = {
        noncurrent_days = 365
      }
    }
  ]
}

variable "bucket_encryption" {
  description = "Enable server-side encryption for bucket"
  type        = bool
  default     = true
}

variable "bucket_block_public_access" {
  description = "Block public access to bucket"
  type        = bool
  default     = true
}

variable "bucket_force_destroy" {
  description = "Force destroy bucket (for testing)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
