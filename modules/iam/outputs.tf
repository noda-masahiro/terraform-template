# IAM Role Outputs
output "role_arns" {
  description = "ARNs of created IAM roles"
  value = {
    for role_name, role in aws_iam_role.this : role_name => role.arn
  }
}

output "role_names" {
  description = "Names of created IAM roles"
  value = {
    for role_name, role in aws_iam_role.this : role_name => role.name
  }
}

# IAM Custom Policy Outputs
output "custom_policy_arns" {
  description = "ARNs of created custom IAM policies"
  value = {
    for policy_name, policy in aws_iam_policy.custom : policy_name => policy.arn
  }
}

output "custom_policy_names" {
  description = "Names of created custom IAM policies"
  value = {
    for policy_name, policy in aws_iam_policy.custom : policy_name => policy.name
  }
}

# IAM Inline Policy Outputs
output "inline_policy_names" {
  description = "Names of created inline policies"
  value = {
    for policy_key, policy in aws_iam_role_policy.inline : policy_key => policy.name
  }
}
