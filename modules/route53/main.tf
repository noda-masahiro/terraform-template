# Route53 Module - Main Configuration

# A Records
resource "aws_route53_record" "a_records" {
  for_each = var.create_dns_records ? { for record in var.a_records : record.name => record } : {}

  zone_id = var.zone_id
  name    = each.value.name == "" || each.value.name == "@" ? var.parent_domain : "${each.value.name}.${var.parent_domain}"
  type    = each.value.type

  dynamic "alias" {
    for_each = each.value.alias != null ? [each.value.alias] : []
    content {
      name                   = alias.value.name
      zone_id                = alias.value.zone_id
      evaluate_target_health = alias.value.evaluate_target_health
    }
  }

  ttl     = each.value.alias == null ? each.value.ttl : null
  records = each.value.alias == null ? each.value.records : null
}

# CNAME Records
resource "aws_route53_record" "cname_records" {
  for_each = var.create_dns_records ? { for record in var.cname_records : record.name => record } : {}

  zone_id = var.zone_id
  name    = each.value.name == "" || each.value.name == "@" ? var.parent_domain : "${each.value.name}.${var.parent_domain}"
  type    = "CNAME"
  ttl     = each.value.ttl
  records = [each.value.record]
}

resource "aws_route53_record" "mx_records" {
  for_each = var.create_dns_records ? { for record in var.mx_records : record.name => record } : {}

  zone_id = var.zone_id
  name    = each.value.name == "" || each.value.name == "@" ? var.parent_domain : "${each.value.name}.${var.parent_domain}"
  type    = "MX"
  ttl     = each.value.ttl
  records = each.value.records
}

# TXT Records
resource "aws_route53_record" "txt_records" {
  for_each = var.create_dns_records ? { for record in var.txt_records : record.name => record } : {}

  zone_id = var.zone_id
  name    = each.value.name == "" || each.value.name == "@" ? var.parent_domain : "${each.value.name}.${var.parent_domain}"
  type    = "TXT"
  ttl     = each.value.ttl
  records = each.value.records
}

# NS Records
resource "aws_route53_record" "ns_records" {
  for_each = var.create_dns_records ? { for record in var.ns_records : record.name => record } : {}

  zone_id = var.zone_id
  name    = each.value.name == "" || each.value.name == "@" ? var.parent_domain : "${each.value.name}.${var.parent_domain}"
  type    = "NS"
  ttl     = each.value.ttl
  records = each.value.records
}

# Health Checks
resource "aws_route53_health_check" "main" {
  for_each = var.create_health_checks ? { for health_check in var.health_checks : health_check.name => health_check } : {}

  fqdn              = each.value.fqdn
  port              = each.value.port
  type              = each.value.type
  resource_path     = each.value.resource_path
  failure_threshold = each.value.failure_threshold
  request_interval  = each.value.request_interval

  tags = each.value.tags
}

# Subdomain NS Records (for delegation)
resource "aws_route53_record" "subdomain_ns" {
  for_each = var.create_subdomain_zones ? {} : {} # aws_route53_zone.subdomains を使わない形に修正

  zone_id = var.zone_id
  name    = each.value.name
  type    = "NS"
  ttl     = 300
  records = each.value.name_servers
}
