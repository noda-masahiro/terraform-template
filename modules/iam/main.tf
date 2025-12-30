# IAM Roles
resource "aws_iam_role" "this" {
  for_each = { for role in var.roles : role.name => role }

  name               = "${var.name_prefix}-${each.value.name}"
  assume_role_policy = each.value.assume_role_policy

  tags = merge(var.common_tags, lookup(each.value, "tags", {}), {
    Name = "${var.name_prefix}-${each.value.name}"
  })
}

# IAM Custom Policies
resource "aws_iam_policy" "custom" {
  for_each = { for policy in var.custom_policies : policy.name => policy }

  name   = "${var.name_prefix}-${each.value.name}"
  policy = each.value.policy

  tags = merge(var.common_tags, lookup(each.value, "tags", {}), {
    Name = "${var.name_prefix}-${each.value.name}"
  })
}

# IAM Role-Policy Attachments (自作カスタムポリシー)
resource "aws_iam_role_policy_attachment" "custom" {
  for_each = {
    for attach in var.policy_attachments :
    join("|", [attach.role, lookup(attach, "policy_name", "")]) => attach
  }
  role       = aws_iam_role.this[each.value.role].name
  policy_arn = aws_iam_policy.custom[each.value.policy_name].arn
}

# IAM Role-Policy Attachments (AWS Managed Policy)
resource "aws_iam_role_policy_attachment" "managed" {
  for_each = {
    for attach in var.managed_policy_attachments :
    join("|", [attach.role, lookup(attach, "policy_arn", "")]) => attach
  }
  role       = aws_iam_role.this[each.value.role].name
  policy_arn = each.value.policy_arn
}

# IAM Inline Policies (per role)
locals {
  inline_policies_flat = flatten([
    for role in var.roles : [
      for policy in lookup(role, "inline_policies", []) : {
        role_name = role.name
        policy    = policy.policy
        name      = policy.name
      }
    ]
  ])
}

resource "aws_iam_role_policy" "inline" {
  for_each = { for p in local.inline_policies_flat : "${p.role_name}|${p.name}" => p }

  name   = each.value.name
  role   = aws_iam_role.this[each.value.role_name].id
  policy = each.value.policy
}
