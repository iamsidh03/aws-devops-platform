# IAM role for External Secrets Operator, delivered to its pod by EKS Pod Identity (no AWS keys in the cluster)
data "aws_iam_policy_document" "pod_identity_trust" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:eks:${var.region}:${local.account_id}:cluster/${local.cluster.cluster_name}"]
    }
  }
}

resource "aws_iam_role" "eso" {
  name               = "${local.name}-external-secrets"
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json
}

# Least privilege: read exactly one secret, the RDS master credentials
data "aws_iam_policy_document" "eso_read_db_secret" {
  statement {
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
    resources = [aws_db_instance.this.master_user_secret[0].secret_arn]
  }
}

resource "aws_iam_role_policy" "eso_read_db_secret" {
  name   = "read-db-secret"
  role   = aws_iam_role.eso.id
  policy = data.aws_iam_policy_document.eso_read_db_secret.json
}

resource "aws_eks_pod_identity_association" "eso" {
  cluster_name    = local.cluster.cluster_name
  namespace       = var.eso_namespace
  service_account = var.eso_service_account
  role_arn        = aws_iam_role.eso.arn
}
