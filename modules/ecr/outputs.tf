output "repository_names" {
  description = "Names of the ECR repositories"
  value       = { for k, repo in aws_ecr_repository.main : k => repo.name }
}

output "repository_arns" {
  description = "ARNs of the ECR repositories"
  value       = { for k, repo in aws_ecr_repository.main : k => repo.arn }
}

output "repository_urls" {
  description = "Repository URLs of the ECR repositories"
  value       = { for k, repo in aws_ecr_repository.main : k => repo.repository_url }
}
