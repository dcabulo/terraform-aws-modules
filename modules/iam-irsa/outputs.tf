output "role_arn" {
  description = "ARN of the IAM role"
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "Name of the IAM role"
  value       = aws_iam_role.this.name
}

output "role_id" {
  description = "Unique ID of the IAM role"
  value       = aws_iam_role.this.unique_id
}

output "service_account_annotation" {
  description = "Annotation to add to the Kubernetes ServiceAccount"
  value       = "eks.amazonaws.com/role-arn: ${aws_iam_role.this.arn}"
}

output "kubernetes_service_account_manifest" {
  description = "Kubernetes ServiceAccount manifest with the IRSA annotation"
  value = var.create_kubernetes_service_account ? yamlencode({
    apiVersion = "v1"
    kind       = "ServiceAccount"
    metadata = {
      name      = var.service_account_name
      namespace = var.namespace
      annotations = {
        "eks.amazonaws.com/role-arn" = aws_iam_role.this.arn
      }
    }
  }) : null
}
