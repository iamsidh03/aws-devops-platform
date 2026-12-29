variable "project" {
  type    = string
  default = "aws-devops-platform"
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "kubernetes_version" {
  description = "EKS version; null uses the current AWS default"
  type        = string
  default     = "1.37"
}

variable "cluster_admin_role_name" {
  description = "IAM role (by name) that gets EKS cluster-admin: the human admin role, not the CI role"
  type        = string
  default     = "AccountFullAccessRole"
}
