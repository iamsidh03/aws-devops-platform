provider "aws" {
  region = var.region

  # Added to every resource this provider creates
  default_tags {
    tags = {
      Project   = var.project
      Env       = "shared"
      Layer     = "00-bootstrap"
      ManagedBy = "terraform"
      Repo      = "${var.github_owner}/${var.github_repo}"
    }
  }
}

# Read-only lookups: they create nothing
data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
}