# CloudWatch Module Outputs

output "log_group_arns" {
  description = "ARNs of the created log groups"
  value       = { for k, lg in aws_cloudwatch_log_group.main : k => lg.arn }
}

output "log_group_names" {
  description = "Names of the created log groups"
  value       = { for k, lg in aws_cloudwatch_log_group.main : k => lg.name }
}

output "alarm_arns" {
  description = "ARNs of the CloudWatch alarms"
  value       = var.create_cloudwatch_alarms ? [for alarm in aws_cloudwatch_metric_alarm.alarms : alarm.arn] : []
}

output "alarm_names" {
  description = "Names of the CloudWatch alarms"
  value       = var.create_cloudwatch_alarms ? [for alarm in aws_cloudwatch_metric_alarm.alarms : alarm.alarm_name] : []
}
