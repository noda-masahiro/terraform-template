# Common Environment Variables

variable "env" {
  description = "Environment name (cmn, dev, stg, prd)"
  type        = string
  default     = "cmn"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
