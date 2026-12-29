# Kyverno verifies cosign signatures stored in ECR: its admission controller needs read-only ECR access
resource "aws_iam_role" "kyverno" {
  name               = "${local.name}-kyverno"
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json
}

resource "aws_iam_role_policy_attachment" "kyverno_ecr_read" {
  role       = aws_iam_role.kyverno.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_eks_pod_identity_association" "kyverno" {
  cluster_name    = local.cluster.cluster_name
  namespace       = "kyverno"
  service_account = "kyverno-admission-controller" # the chart's admission controller ServiceAccount
  role_arn        = aws_iam_role.kyverno.arn
}
