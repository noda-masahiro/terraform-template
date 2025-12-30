# VPC Module Outputs

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "vpc_arn" {
  description = "ARN of the VPC"
  value       = aws_vpc.main.arn
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "protected_subnet_ids" {
  description = "IDs of the protected subnets"
  value       = aws_subnet.protected[*].id
}

output "database_subnet_group_name" {
  description = "Name of the database subnet group"
  value       = aws_db_subnet_group.private.name
}

output "database_subnet_group_arn" {
  description = "ARN of the database subnet group"
  value       = aws_db_subnet_group.private.arn
}

output "nat_gateway_ids" {
  description = "IDs of the NAT Gateways"
  value       = aws_nat_gateway.main[*].id
}

output "nat_gateway_public_ips" {
  description = "Public IPs of the NAT Gateways"
  value       = aws_eip.nat[*].public_ip
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public[*].id
}

output "private_route_table_ids" {
  description = "IDs of the private route tables"
  value       = aws_route_table.private[*].id
}

output "protected_route_table_ids" {
  description = "IDs of the protected route tables"
  value       = aws_route_table.protected[*].id
}

output "flow_log_arn" {
  description = "ARN of the VPC Flow Log"
  value       = aws_flow_log.main.arn
}

# VPC Endpoint Outputs
output "s3_vpc_endpoint_id" {
  description = "ID of the S3 VPC Gateway Endpoint"
  value       = aws_vpc_endpoint.s3.id
}

output "cloudwatch_vpc_endpoint_id" {
  description = "ID of the CloudWatch VPC Interface Endpoint"
  value       = aws_vpc_endpoint.cloudwatch.id
}

output "cloudwatchlogs_vpc_endpoint_id" {
  description = "ID of the CloudWatchLogs VPC Interface Endpoint"
  value       = aws_vpc_endpoint.cloudwatchlogs.id
}

output "ssm_vpc_endpoint_id" {
  description = "ID of the SSM VPC Interface Endpoint"
  value       = aws_vpc_endpoint.ssm.id
}

output "ssmmessages_vpc_endpoint_id" {
  description = "ID of the SSMMessages VPC Interface Endpoint"
  value       = aws_vpc_endpoint.ssmmessages.id
}

output "secretsmanager_vpc_endpoint_id" {
  description = "ID of the SecretsManager VPC Interface Endpoint"
  value       = aws_vpc_endpoint.secretsmanager.id
}

output "ecrapi_vpc_endpoint_id" {
  description = "ID of the ECR API VPC Interface Endpoint"
  value       = aws_vpc_endpoint.ecrapi.id
}

output "ecrdkr_vpc_endpoint_id" {
  description = "ID of the ECR Docker VPC Interface Endpoint"
  value       = aws_vpc_endpoint.ecrdkr.id
}

output "ses_vpc_endpoint_id" {
  description = "ID of the SES VPC Interface Endpoint"
  value       = aws_vpc_endpoint.ses.id
}

