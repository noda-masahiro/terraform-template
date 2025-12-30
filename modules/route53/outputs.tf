# Route53 Module Outputs

output "a_record_names" {
  description = "Names of the A records"
  value       = { for k, v in aws_route53_record.a_records : k => v.name }
}

output "a_record_fqdns" {
  description = "FQDNs of the A records"
  value       = { for k, v in aws_route53_record.a_records : k => v.fqdn }
}

output "cname_record_names" {
  description = "Names of the CNAME records"
  value       = { for k, v in aws_route53_record.cname_records : k => v.name }
}

output "cname_record_fqdns" {
  description = "FQDNs of the CNAME records"
  value       = { for k, v in aws_route53_record.cname_records : k => v.fqdn }
}

output "mx_record_names" {
  description = "Names of the MX records"
  value       = { for k, v in aws_route53_record.mx_records : k => v.name }
}

output "mx_record_fqdns" {
  description = "FQDNs of the MX records"
  value       = { for k, v in aws_route53_record.mx_records : k => v.fqdn }
}

output "txt_record_names" {
  description = "Names of the TXT records"
  value       = { for k, v in aws_route53_record.txt_records : k => v.name }
}

output "txt_record_fqdns" {
  description = "FQDNs of the TXT records"
  value       = { for k, v in aws_route53_record.txt_records : k => v.fqdn }
}

output "ns_record_names" {
  description = "Names of the NS records"
  value       = { for k, v in aws_route53_record.ns_records : k => v.name }
}

output "ns_record_fqdns" {
  description = "FQDNs of the NS records"
  value       = { for k, v in aws_route53_record.ns_records : k => v.fqdn }
}

output "health_check_ids" {
  description = "IDs of the health checks"
  value       = { for k, v in aws_route53_health_check.main : k => v.id }
}

output "health_check_arns" {
  description = "ARNs of the health checks"
  value       = { for k, v in aws_route53_health_check.main : k => v.arn }
}

output "subdomain_ns_record_names" {
  description = "Names of the subdomain NS delegation records"
  value       = { for k, v in aws_route53_record.subdomain_ns : k => v.name }
}

output "subdomain_ns_record_fqdns" {
  description = "FQDNs of the subdomain NS delegation records"
  value       = { for k, v in aws_route53_record.subdomain_ns : k => v.fqdn }
}
