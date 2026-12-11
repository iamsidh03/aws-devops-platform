# ---------- 1. Trust GitHub as an identity provider ----------
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# ---------- 2. Which GitHub jobs may use which role ----------
locals {
  #github_repo = "${var.github_owner}/${var.github_repo}"
    # Immutable subject format: owner@owner_id/repo@repo_id
  github_repo = "${var.github_owner}@${var.github_owner_id}/${var.github_repo}@${var.github_repo_id}"
  oidc_host   = "token.actions.githubusercontent.com"

  # role name => the token "sub" claim allowed to assume it
  github_roles = {
    "ci-ecr-push"     = "repo:${local.github_repo}:ref:refs/heads/main"
    "terraform-plan"  = "repo:${local.github_repo}:pull_request"
    "terraform-apply" = "repo:${local.github_repo}:environment:production"
  }
}

data "aws_iam_policy_document" "github_trust" {
  for_each = local.github_roles

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_host}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_host}:sub"
      values   = [each.value]
    }
  }
}

# ---------- 3. The roles ----------
resource "aws_iam_role" "github" {
  for_each = local.github_roles

  name                 = "${var.project}-${each.key}"
  description          = "Assumed by GitHub Actions (${each.value})"
  assume_role_policy   = data.aws_iam_policy_document.github_trust[each.key].json
  max_session_duration = 7200 # EKS create/destroy can take ~20 minutes
}

# ---------- 4a. ci-ecr-push: push images to our repos only ----------
data "aws_iam_policy_document" "ecr_push" {
  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "PushToProjectRepos"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeImages",
      "ecr:DescribeImageScanFindings",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [for repo in aws_ecr_repository.this : repo.arn]
  }
}

resource "aws_iam_role_policy" "ecr_push" {
  name   = "ecr-push"
  role   = aws_iam_role.github["ci-ecr-push"].id
  policy = data.aws_iam_policy_document.ecr_push.json
}

# ---------- 4b. terraform-plan: read-only + state bucket ----------
resource "aws_iam_role_policy_attachment" "plan_readonly" {
  role       = aws_iam_role.github["terraform-plan"].name
  policy_arn = "arn:${local.partition}:iam::aws:policy/ReadOnlyAccess"
}

data "aws_iam_policy_document" "tfstate_access" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.tfstate.arn]
  }

  statement {
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.tfstate.arn}/*"]
  }
}

resource "aws_iam_role_policy" "plan_tfstate" {
  name   = "tfstate-access"
  role   = aws_iam_role.github["terraform-plan"].id
  policy = data.aws_iam_policy_document.tfstate_access.json
}

# ---------- 4c. terraform-apply: full access, behind approval ----------
# Scoped down in Step 16 (security hardening)
resource "aws_iam_role_policy_attachment" "apply_admin" {
  role       = aws_iam_role.github["terraform-apply"].name
  policy_arn = "arn:${local.partition}:iam::aws:policy/AdministratorAccess"
}