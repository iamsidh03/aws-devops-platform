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
