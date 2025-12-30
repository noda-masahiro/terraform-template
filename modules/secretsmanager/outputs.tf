# SecretsManager Module Outputs

output "secret_arns" {
  description = "ARNs of the created secrets"
  value       = { for k, secret in aws_secretsmanager_secret.main : k => secret.arn }
}

output "secret_names" {
  description = "Names of the created secrets"
  value       = { for k, secret in aws_secretsmanager_secret.main : k => secret.name }
}

output "secret_ids" {
  description = "IDs of the created secrets"
  value       = { for k, secret in aws_secretsmanager_secret.main : k => secret.id }
}
