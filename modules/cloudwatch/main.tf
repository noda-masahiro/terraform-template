# CloudWatch Module - Main Configuration

# Application Log Group
resource "aws_cloudwatch_log_group" "main" {
  for_each = { for lg in var.log_groups : lg.name => lg }

  name              = each.value.name
  retention_in_days = try(each.value.retention_in_days, 30)
  tags              = merge(var.common_tags, var.tags, try(each.value.tags, {}))
}

# CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "alarms" {
  for_each = var.create_cloudwatch_alarms ? var.alarms : {}

  alarm_name                = each.value.alarm_name
  comparison_operator       = each.value.comparison_operator
  evaluation_periods        = each.value.evaluation_periods
  metric_name               = each.value.metric_name
  namespace                 = each.value.namespace
  period                    = each.value.period
  statistic                 = each.value.statistic
  threshold                 = each.value.threshold
  alarm_description         = each.value.alarm_description
  alarm_actions             = each.value.alarm_actions
  ok_actions                = each.value.ok_actions
  insufficient_data_actions = each.value.insufficient_data_actions

  tags = merge(var.common_tags, var.tags, {
    Name = each.value.alarm_name
  })
}
