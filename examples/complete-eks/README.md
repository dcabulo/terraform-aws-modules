# complete-eks example

End-to-end example that provisions a production-ready EKS cluster using
all four modules together: **vpc**, **eks**, **ecr**, and **iam-irsa**.

## What gets created

| Resource | Details |
|---|---|
| VPC | 3 private + 3 public subnets across 3 AZs, NAT Gateway(s), optional Flow Logs |
| EKS cluster | Kubernetes 1.29, private + public endpoint, control-plane logs |
| Node groups | `system` (ON_DEMAND t3.medium) + `apps` (SPOT t3.large/t3a.large) |
| EKS add-ons | CoreDNS, kube-proxy, VPC CNI, EBS CSI driver |
| ECR repositories | `api`, `worker`, `frontend` — immutable tags + lifecycle policies |
| IRSA roles | AWS Load Balancer Controller, External Secrets Operator, Cluster Autoscaler |

## Usage

```bash
# Copy and customise the tfvars
cp terraform.tfvars.example terraform.tfvars

terraform init
terraform plan
terraform apply
```

After apply, configure `kubectl`:

```bash
$(terraform output -raw kubeconfig_command)
kubectl get nodes
```

## Inputs

| Name | Default | Description |
|---|---|---|
| `aws_region` | `us-east-1` | AWS region |
| `environment` | `dev` | Environment label (`dev` uses a single NAT GW; `prod` uses one per AZ + Flow Logs) |
| `cluster_name` | `my-cluster` | Cluster name prefix |
| `cluster_version` | `1.29` | Kubernetes version |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | VPC ID |
| `cluster_name` | EKS cluster name |
| `cluster_endpoint` | Kubernetes API endpoint |
| `ecr_repository_urls` | Map of ECR repository URLs |
| `irsa_load_balancer_controller_role_arn` | IAM role for AWS LBC |
| `irsa_external_secrets_role_arn` | IAM role for External Secrets |
| `irsa_cluster_autoscaler_role_arn` | IAM role for Cluster Autoscaler |
