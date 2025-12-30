output "alb_arn" {
  description = "ARN of the ALB"
  value       = aws_alb.main.arn
}

output "alb_dns_name" {
  description = "DNS name of the ALB"
  value       = aws_alb.main.dns_name
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_alb_target_group.main.arn
}

output "listener_arn" {
  description = "ARN of the ALB listener"
  value       = aws_alb_listener.main.arn
}

output "dns_name" {
  value = aws_alb.main.dns_name
}
output "zone_id" {
  value = aws_alb.main.zone_id
}
