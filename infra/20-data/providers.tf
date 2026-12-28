provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
      Layer       = "20-data"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

# Network facts published by the cluster layer (no hard-coded IDs)
data "terraform_remote_state" "cluster" {
  backend = "s3"
  config = {
    bucket = "${var.project}-tfstate-${data.aws_caller_identity.current.account_id}"
    key    = "10-cluster/terraform.tfstate"
    region = var.region
  }
}

locals {
  name       = "${var.project}-${var.environment}"
  account_id = data.aws_caller_identity.current.account_id
  cluster    = data.terraform_remote_state.cluster.outputs
}
