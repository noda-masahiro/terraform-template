output "cluster_id" {
  description = "ID of the RDS cluster"
  value       = aws_rds_cluster.main.id
}

output "cluster_arn" {
  description = "ARN of the RDS cluster"
  value       = aws_rds_cluster.main.arn
}

output "cluster_endpoint" {
  description = "Endpoint of the RDS cluster"
  value       = aws_rds_cluster.main.endpoint
}

output "cluster_reader_endpoint" {
  description = "Reader endpoint of the RDS cluster"
  value       = aws_rds_cluster.main.reader_endpoint
}

output "instance_id" {
  description = "ID of the RDS cluster instance"
  value       = aws_rds_cluster_instance.main.id
}

output "instance_arn" {
  description = "ARN of the RDS cluster instance"
  value       = aws_rds_cluster_instance.main.arn
}

output "parameter_group_name" {
  description = "Name of the cluster parameter group"
  value       = aws_rds_cluster_parameter_group.main.name
}
