# Cluster admins are explicit. With "creator gets admin", the CI apply role would become admin
# and the human admin's access entry would be replaced the first time CI applied.
data "aws_iam_role" "cluster_admin" {
  name = var.cluster_admin_role_name # the ARN (including its /managed/ path) is looked up, never typed
}

# Same access entry, new name in state: rename instead of destroy + create (no access gap)
moved {
  from = module.eks.aws_eks_access_entry.this["cluster_creator"]
  to   = module.eks.aws_eks_access_entry.this["admin"]
}

moved {
  from = module.eks.aws_eks_access_policy_association.this["cluster_creator_admin"]
  to   = module.eks.aws_eks_access_policy_association.this["admin_admin"]
}
