terraform {
  backend "s3" {
    key          = "00-bootstrap/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
    # bucket is passed at init: terraform init -backend-config=backend.hcl
  }
}