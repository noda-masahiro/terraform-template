output "web_acl_id" {
  description = "ID of the WAF WebACL"
  value       = aws_wafv2_web_acl.main.id
}

output "web_acl_arn" {
  description = "ARN of the WAF WebACL"
  value       = aws_wafv2_web_acl.main.arn
}

output "web_acl_name" {
  description = "Name of the WAF WebACL"
  value       = aws_wafv2_web_acl.main.name
}

output "attached_alb_arns" {
  description = "List of ALB ARNs attached to this WAF ACL"
  value       = [for assoc in aws_wafv2_web_acl_association.main : assoc.resource_arn]
}
