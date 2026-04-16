output "repository_urls" {
  description = "Map of repository logical name to full URL"
  value = {
    for k, v in aws_ecr_repository.this : k => v.repository_url
  }
}

output "repository_arns" {
  description = "Map of repository logical name to ARN"
  value = {
    for k, v in aws_ecr_repository.this : k => v.arn
  }
}

output "repository_names" {
  description = "Map of repository logical name to ECR repository name"
  value = {
    for k, v in aws_ecr_repository.this : k => v.name
  }
}

output "registry_id" {
  description = "AWS account ID of the ECR registry"
  value       = data.aws_caller_identity.current.account_id
}

output "login_command" {
  description = "Docker login command for the ECR registry"
  value       = "aws ecr get-login-password --region ${data.aws_region.current.name} | docker login --username AWS --password-stdin ${data.aws_caller_identity.current.account_id}.dkr.ecr.${data.aws_region.current.name}.amazonaws.com"
}
