variable "env" {
  description = "Environment name (e.g. dev, stg, prd)"
  type        = string
}

variable "cdn_host_name" {
  description = "Subdomain to use for CloudFront alias (before .sample-project.jp)"
  type        = string
}

variable "route53_zone_name" {
  description = "Route53 parent zone name (e.g. sample-project.jp)"
  type        = string
}

variable "s3_bucket_regional_domain_name" {
  description = "S3 bucket regional domain name for CloudFront origin"
  type        = string
}

variable "s3_bucket_id" {
  description = "S3 bucket ID for CloudFront origin_id"
  type        = string
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for CloudFront distribution"
  type        = string
}

variable "ordered_cache_behaviors" {
  description = "List of ordered cache behaviors for CloudFront distribution"
  type = list(object({
    path_pattern           = string
    allowed_methods        = list(string)
    cached_methods         = list(string)
    viewer_protocol_policy = string
    cache_policy_id        = string
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to CloudFront resources"
  type        = map(string)
  default     = {}
}
