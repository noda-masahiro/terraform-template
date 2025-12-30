# ECS Module Outputs

output "cluster_id" {
  description = "ID of the ECS cluster"
  value       = aws_ecs_cluster.main.id
}

output "cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

output "cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "task_definition_arns" {
  description = "ARNs of the created task definitions"
  value = merge(
    { for k, task_def in aws_ecs_task_definition.main_external : k => task_def.arn },
    { for k, task_def in aws_ecs_task_definition.main_internal : k => task_def.arn }
  )
}

output "task_definition_families" {
  description = "Family names of the created task definitions"
  value = merge(
    { for k, task_def in aws_ecs_task_definition.main_external : k => task_def.family },
    { for k, task_def in aws_ecs_task_definition.main_internal : k => task_def.family }
  )
}

output "service_arns" {
  description = "ARNs of the created ECS services"
  value       = { for k, service in aws_ecs_service.main : k => service.id }
}

output "service_names" {
  description = "Names of the created ECS services"
  value       = { for k, service in aws_ecs_service.main : k => service.name }
}
