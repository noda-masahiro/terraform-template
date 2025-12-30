# Route53 Module Variables

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "owner" {
  description = "Resource owner"
  type        = string
}

# Main Hosted Zone
variable "create_main_hosted_zone" {
  description = "Create main hosted zone"
  type        = bool
  default     = true
}

variable "domain_name" {
  description = "Main domain name"
  type        = string
}

variable "main_hosted_zone_comment" {
  description = "Comment for main hosted zone"
  type        = string
  default     = "Main domain hosted zone"
}

# Subdomain Hosted Zones
variable "create_subdomain_zones" {
  description = "Create subdomain hosted zones"
  type        = bool
  default     = false
}

variable "subdomains" {
  description = "List of subdomains to create"
  type        = list(string)
  default     = []
}

# DNS Records
variable "create_dns_records" {
  description = "Create DNS records"
  type        = bool
  default     = true
}

variable "a_records" {
  description = "A records to create"
  type = list(object({
    name    = string
    type    = string
    ttl     = number
    records = list(string)
    alias = optional(object({
      name                   = string
      zone_id                = string
      evaluate_target_health = bool
    }))
  }))
  default = []
}

variable "cname_records" {
  description = "CNAME records to create"
  type = list(object({
    name   = string
    ttl    = number
    record = string
  }))
  default = []
}

variable "mx_records" {
  description = "MX records to create"
  type = list(object({
    name    = string
    ttl     = number
    records = list(string)
  }))
  default = []
}

variable "txt_records" {
  description = "TXT records to create"
  type = list(object({
    name    = string
    ttl     = number
    records = list(string)
  }))
  default = []
}

variable "ns_records" {
  description = "NS records to create"
  type = list(object({
    name    = string
    ttl     = number
    records = list(string)
  }))
  default = []
}

# Health Checks
variable "create_health_checks" {
  description = "Create health checks"
  type        = bool
  default     = false
}

variable "health_checks" {
  description = "Health checks to create"
  type = list(object({
    name              = string
    fqdn              = string
    port              = number
    type              = string
    resource_path     = string
    failure_threshold = number
    request_interval  = number
    tags              = map(string)
  }))
  default = []
}

# Tags
variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}

variable "zone_id" {
  description = "Route53 parent zone id"
  type        = string
}

variable "admin_host_name" {
  description = "adminのホスト名 (例: admin)"
  type        = string
}

variable "user_host_name" {
  description = "userのホスト名 (例: user)"
  type        = string
}

variable "cdn_host_name" {
  description = "cloudfrontのホスト名 (例: static)"
  type        = string
  default     = null
}

variable "parent_domain" {
  description = "親ドメイン (例: sample-project.jp)"
  type        = string
}

variable "env" {
  description = "環境名 (例: dev, stg, prd)"
  type        = string
}

variable "alb_admin_dns_name" {
  description = "admin ALBのDNS名"
  type        = string
  default     = null
}

variable "alb_admin_zone_id" {
  description = "admin ALBのzone id"
  type        = string
  default     = null
}

variable "alb_user_dns_name" {
  description = "user ALBのDNS名"
  type        = string
  default     = null
}

variable "alb_user_zone_id" {
  description = "user ALBのzone id"
  type        = string
  default     = null
}

variable "cloudfront_domain_name" {
  description = "CloudFrontのドメイン名"
  type        = string
  default     = null
}

variable "cloudfront_zone_id" {
  description = "CloudFrontのzone id"
  type        = string
  default     = null
}
