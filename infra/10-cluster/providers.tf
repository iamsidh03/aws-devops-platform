provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = var.project
      Env       = "dev"
      Layer     = "10-cluster"
      ManagedBy = "terraform"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name     = "${var.project}-dev"
  vpc_cidr = "10.0.0.0/16"
  azs      = slice(data.aws_availability_zones.available.names, 0, 2)
}
