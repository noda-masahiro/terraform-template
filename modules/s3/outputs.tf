# S3 Module Outputs

output "bucket_name" {
  description = "Name of the bucket"
  value       = aws_s3_bucket.main.bucket
}

output "arn" {
  description = "ARN of the bucket"
  value       = aws_s3_bucket.main.arn
}

output "id" {
  description = "ID of the bucket"
  value       = aws_s3_bucket.main.id
}

output "bucket_regional_domain_name" {
  description = "Regional Bucket Name of the bucket"
  value       = aws_s3_bucket.main.bucket_regional_domain_name
}

