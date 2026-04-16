# ── VPC Outputs ──────────────────────────────────────────────────────────────

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

# ── EKS Outputs ──────────────────────────────────────────────────────────────

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_version" {
  description = "Kubernetes version"
  value       = module.eks.cluster_version
}

output "oidc_provider_arn" {
  description = "OIDC provider ARN (used for IRSA)"
  value       = module.eks.oidc_provider_arn
}

output "kubeconfig_command" {
  description = "Run this command to configure kubectl"
  value       = module.eks.kubeconfig_command
}

# ── ECR Outputs ──────────────────────────────────────────────────────────────

output "ecr_repository_urls" {
  description = "ECR repository URLs keyed by logical name"
  value       = module.ecr.repository_urls
}

output "ecr_login_command" {
  description = "Docker login command for the ECR registry"
  value       = module.ecr.login_command
}

# ── IRSA Outputs ─────────────────────────────────────────────────────────────

output "irsa_load_balancer_controller_role_arn" {
  description = "IAM role ARN for the AWS Load Balancer Controller"
  value       = module.irsa_load_balancer_controller.role_arn
}

output "irsa_external_secrets_role_arn" {
  description = "IAM role ARN for the External Secrets Operator"
  value       = module.irsa_external_secrets.role_arn
}

output "irsa_cluster_autoscaler_role_arn" {
  description = "IAM role ARN for the Cluster Autoscaler"
  value       = module.irsa_cluster_autoscaler.role_arn
}
