output "id" {
  description = "The ID of the instance"
  value       = aws_instance.main.id
}

output "private_ip" {
  description = "The private IP address assigned to the instance"
  value       = aws_instance.main.private_ip
}

output "public_ip" {
  description = "The public IP address assigned to the instance (if applicable)"
  value       = aws_instance.main.public_ip
}

output "arn" {
  description = "The ARN of the instance"
  value       = aws_instance.main.arn
}

output "instance_profile_name" {
  description = "The name of the instance profile (if created by this module)"
  value       = aws_iam_instance_profile.main.name
}
