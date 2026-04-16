# terraform-aws-modules

Production-ready Terraform modules for AWS — built with real infrastructure in mind.

## Modules

| Module | Description |
|---|---|
| [vpc](./modules/vpc) | VPC with public/private subnets, NAT Gateways, and optional Flow Logs |
| [eks](./modules/eks) | EKS cluster with managed node groups, OIDC provider, and add-ons |
| [iam-irsa](./modules/iam-irsa) | IAM roles for EKS service accounts (IRSA) |
| [ecr](./modules/ecr) | ECR repositories with lifecycle policies and cross-account access |

## Examples

| Example | Description |
|---|---|
| [complete-eks](./examples/complete-eks) | Full EKS stack: VPC + EKS + ECR + three IRSA roles |

---

## Module reference

### `vpc`

Creates a VPC with separate public and private subnet tiers, an Internet
Gateway, configurable NAT Gateways (single or one-per-AZ), and optional
VPC Flow Logs. Subnets are automatically tagged for EKS load-balancer
discovery when `cluster_name` is provided.

```hcl
module "vpc" {
  source = "./modules/vpc"

  name = "my-cluster"
  cidr = "10.0.0.0/16"
  azs  = ["us-east-1a", "us-east-1b", "us-east-1c"]

  private_subnets = ["10.0.0.0/20", "10.0.16.0/20", "10.0.32.0/20"]
  public_subnets  = ["10.0.48.0/24", "10.0.49.0/24", "10.0.50.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = false   # one NAT GW per AZ for HA
  cluster_name       = "my-cluster"
}
```

**Key outputs:** `vpc_id`, `private_subnet_ids`, `public_subnet_ids`, `nat_public_ips`

---

### `eks`

Provisions an EKS cluster with its IAM roles, security groups, OIDC
provider, managed node groups, and optional KMS encryption. Node groups
support both `ON_DEMAND` and `SPOT` capacity types, taints/labels, and
per-group subnet overrides.

```hcl
module "eks" {
  source = "./modules/eks"

  cluster_name    = "my-cluster"
  cluster_version = "1.29"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.private_subnet_ids

  node_groups = {
    system = {
      instance_types = ["t3.medium"]
      min_size       = 2
      max_size       = 4
      desired_size   = 2
    }
    apps = {
      instance_types = ["t3.large", "t3a.large"]
      capacity_type  = "SPOT"
      min_size       = 1
      max_size       = 20
      desired_size   = 3
    }
  }
}
```

**Key outputs:** `cluster_endpoint`, `oidc_provider_arn`, `oidc_provider_url`, `kubeconfig_command`

---

### `iam-irsa`

Creates an IAM role with an OIDC trust policy scoped to a specific
Kubernetes service account. Supports attaching multiple managed policies,
an inline policy, and multiple service accounts for the same role.

```hcl
module "irsa_s3" {
  source = "./modules/iam-irsa"

  role_name            = "my-cluster-s3-reader"
  oidc_provider_arn    = module.eks.oidc_provider_arn
  oidc_provider_url    = module.eks.oidc_provider_url
  namespace            = "my-app"
  service_account_name = "my-app"

  policy_arns = ["arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"]
}
```

Annotate the Kubernetes ServiceAccount:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: my-app
  namespace: my-app
  annotations:
    eks.amazonaws.com/role-arn: <role_arn output>
```

**Key outputs:** `role_arn`, `role_name`, `service_account_annotation`

---

### `ecr`

Creates one or more ECR repositories with configurable tag mutability, image
scanning, KMS encryption, lifecycle policies, and optional cross-account
repository policies.

```hcl
module "ecr" {
  source = "./modules/ecr"

  repositories = {
    api = {
      name                 = "my-cluster/api"
      image_tag_mutability = "IMMUTABLE"
      scan_on_push         = true
      lifecycle_policy = {
        tagged_image_count  = 20
        untagged_image_days = 7
        keep_prefixes       = ["v", "release-"]
      }
    }
  }
}
```

**Key outputs:** `repository_urls`, `repository_arns`, `login_command`

---

## Requirements

| Tool | Version |
|---|---|
| Terraform | >= 1.5.0 |
| AWS provider | >= 5.0 |
| TLS provider | >= 4.0 |

## Versioning

This repository uses [Semantic Versioning](https://semver.org/). Pin modules
to a specific tag in production:

```hcl
module "vpc" {
  source = "git::https://github.com/<org>/terraform-aws-modules.git//modules/vpc?ref=v1.0.0"
  # ...
}
```

## Contributing

1. Open an issue describing the change.
2. Fork the repository and create a feature branch.
3. Run `terraform fmt -recursive` before committing.
4. Open a pull request — CI runs `terraform validate` and `tflint` on all modules.

## License

MIT
