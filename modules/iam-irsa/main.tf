# ── IRSA Trust Policy ─────────────────────────────────────────────────────────

locals {
  # Build the list of all service accounts that can assume this role
  all_service_accounts = concat(
    [{
      namespace            = var.namespace
      service_account_name = var.service_account_name
    }],
    var.additional_service_accounts,
  )

  # Subject strings used in the OIDC condition
  subject_strings = [
    for sa in local.all_service_accounts :
    "system:serviceaccount:${sa.namespace}:${sa.service_account_name}"
  ]
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:sub"
      values   = local.subject_strings
    }
  }
}

# ── IAM Role ──────────────────────────────────────────────────────────────────

resource "aws_iam_role" "this" {
  name                 = var.role_name
  description          = var.role_description != "" ? var.role_description : "IRSA role for ${var.namespace}/${var.service_account_name}"
  path                 = var.role_path
  assume_role_policy   = data.aws_iam_policy_document.assume_role.json
  max_session_duration = var.max_session_duration

  tags = merge(var.tags, {
    "eks/namespace"       = var.namespace
    "eks/service-account" = var.service_account_name
  })
}

# ── Managed Policy Attachments ────────────────────────────────────────────────

resource "aws_iam_role_policy_attachment" "managed" {
  count = length(var.policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = var.policy_arns[count.index]
}

# ── Inline Policy ─────────────────────────────────────────────────────────────

resource "aws_iam_role_policy" "inline" {
  count = var.inline_policy != "" ? 1 : 0

  name   = "${var.role_name}-inline"
  role   = aws_iam_role.this.id
  policy = var.inline_policy
}
