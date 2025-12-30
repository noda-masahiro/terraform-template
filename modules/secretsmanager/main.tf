# SecretsManager Module - Main Configuration

resource "aws_secretsmanager_secret" "main" {
  for_each = { for secret in var.secrets : secret.name => secret }

  name        = "${var.env}/${each.value.name}"
  description = each.value.description

  tags = merge(var.common_tags, var.tags, each.value.tags, {
    Name = "${var.name_prefix}-${each.value.tag_name}"
  })
}
