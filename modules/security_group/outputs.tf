# Security Group Module Outputs

output "vpc_endpoint_security_group_id" {
  description = "VPC endpoint security group ID"
  value       = var.enable_vpc_endpoint_sg ? aws_security_group.vpc_endpoint[0].id : null
}

output "ses_vpc_endpoint_security_group_id" {
  description = "SES VPC endpoint security group ID"
  value       = var.enable_ses_vpc_endpoint_sg ? aws_security_group.ses_vpc_endpoint[0].id : null
}

output "db_client_security_group_id" {
  description = "DB client security group ID"
  value       = var.enable_db_client_sg ? aws_security_group.db_client[0].id : null
}

output "postgresql_security_group_id" {
  description = "PostgreSQL RDS security group ID"
  value       = var.enable_postgresql_sg ? aws_security_group.postgresql[0].id : null
}

output "admin_alb_security_group_id" {
  description = "Admin ALB security group ID"
  value       = var.enable_admin_alb_sg ? aws_security_group.admin_alb[0].id : null
}

output "user_alb_security_group_id" {
  description = "User ALB security group ID"
  value       = var.enable_user_alb_sg ? aws_security_group.user_alb[0].id : null
}

output "admin_ecs_security_group_id" {
  description = "Admin ECS security group ID"
  value       = var.enable_admin_ecs_sg ? aws_security_group.admin_ecs[0].id : null
}

output "user_ecs_security_group_id" {
  description = "User ECS security group ID"
  value       = var.enable_user_ecs_sg ? aws_security_group.user_ecs[0].id : null
}

# All security group IDs as a map
output "security_group_ids" {
  description = "Map of all security group IDs"
  value = {
    vpc_endpoint     = var.enable_vpc_endpoint_sg ? aws_security_group.vpc_endpoint[0].id : null
    ses_vpc_endpoint = var.enable_ses_vpc_endpoint_sg ? aws_security_group.ses_vpc_endpoint[0].id : null
    db_client        = var.enable_db_client_sg ? aws_security_group.db_client[0].id : null
    postgresql       = var.enable_postgresql_sg ? aws_security_group.postgresql[0].id : null
    admin_alb        = var.enable_admin_alb_sg ? aws_security_group.admin_alb[0].id : null
    user_alb         = var.enable_user_alb_sg ? aws_security_group.user_alb[0].id : null
    admin_ecs        = var.enable_admin_ecs_sg ? aws_security_group.admin_ecs[0].id : null
    user_ecs         = var.enable_user_ecs_sg ? aws_security_group.user_ecs[0].id : null
  }
}
