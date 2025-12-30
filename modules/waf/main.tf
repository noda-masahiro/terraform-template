resource "aws_wafv2_web_acl" "main" {
  name        = "${var.name_prefix}-acl"
  description = "Managed rule created by Terraform."
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = var.rules
    content {
      name     = rule.value.name
      priority = rule.value.priority
      override_action {
        count {}
      }
      statement {
        managed_rule_group_statement {
          name        = rule.value.name
          vendor_name = "AWS"
        }
      }
      visibility_config {
        cloudwatch_metrics_enabled = rule.value.cloudwatch_metrics_enabled
        metric_name                = "${rule.value.name}WafMetric"
        sampled_requests_enabled   = rule.value.sampled_requests_enabled
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "TerraformWebMetric"
    sampled_requests_enabled   = true
  }

  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-waf-rule"
  })
}

resource "aws_wafv2_web_acl_association" "main" {
  for_each     = { for arn in var.alb_arns : arn => arn }
  resource_arn = each.key
  web_acl_arn  = aws_wafv2_web_acl.main.arn
}

resource "aws_wafv2_web_acl_logging_configuration" "main" {
  count                   = var.log_group_arn != null ? 1 : 0
  log_destination_configs = [var.log_group_arn]
  resource_arn            = aws_wafv2_web_acl.main.arn
  logging_filter {
    default_behavior = "DROP"
    filter {
      behavior = "KEEP"
      condition {
        action_condition {
          action = "COUNT"
        }
      }
      requirement = "MEETS_ALL"
    }
  }
}
