data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# ── ECR Repositories ─────────────────────────────────────────────────────────

resource "aws_ecr_repository" "this" {
  for_each = var.repositories

  name                 = each.value.name
  image_tag_mutability = each.value.image_tag_mutability
  force_delete         = each.value.force_delete

  image_scanning_configuration {
    scan_on_push = each.value.scan_on_push
  }

  encryption_configuration {
    encryption_type = each.value.encryption_type
    kms_key         = each.value.kms_key
  }

  tags = merge(var.tags, each.value.tags, { Name = each.value.name })
}

# ── Lifecycle Policies ────────────────────────────────────────────────────────

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = {
    for k, v in var.repositories : k => v
    if v.lifecycle_policy != null
  }

  repository = aws_ecr_repository.this[each.key].name

  policy = jsonencode({
    rules = concat(
      # Keep the last N tagged images with approved prefixes
      [
        for idx, prefix in coalesce(each.value.lifecycle_policy.keep_prefixes, []) : {
          rulePriority = idx + 1
          description  = "Keep last ${coalesce(each.value.lifecycle_policy.tagged_image_count, 10)} images tagged with ${prefix}"
          selection = {
            tagStatus     = "tagged"
            tagPrefixList = [prefix]
            countType     = "imageCountMoreThan"
            countNumber   = coalesce(each.value.lifecycle_policy.tagged_image_count, 10)
          }
          action = { type = "expire" }
        }
      ],
      # Expire untagged images
      [{
        rulePriority = length(coalesce(each.value.lifecycle_policy.keep_prefixes, [])) + 1
        description  = "Expire untagged images older than ${coalesce(each.value.lifecycle_policy.untagged_image_days, 14)} days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = coalesce(each.value.lifecycle_policy.untagged_image_days, 14)
        }
        action = { type = "expire" }
      }],
    )
  })
}

# ── Repository Policies (cross-account access) ────────────────────────────────

resource "aws_ecr_repository_policy" "this" {
  for_each = {
    for k, v in var.repositories : k => v
    if length(v.allowed_read_principals) > 0 || length(v.allowed_push_principals) > 0
  }

  repository = aws_ecr_repository.this[each.key].name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      length(each.value.allowed_read_principals) > 0 ? [{
        Sid    = "AllowPull"
        Effect = "Allow"
        Principal = {
          AWS = each.value.allowed_read_principals
        }
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:DescribeRepositories",
          "ecr:DescribeImages",
          "ecr:ListImages",
        ]
      }] : [],
      length(each.value.allowed_push_principals) > 0 ? [{
        Sid    = "AllowPush"
        Effect = "Allow"
        Principal = {
          AWS = each.value.allowed_push_principals
        }
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
        ]
      }] : [],
    )
  })
}
