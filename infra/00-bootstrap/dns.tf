# Route 53 hosted zone for your domain.
# Created only when var.domain_name is set.
resource "aws_route53_zone" "main" {
  count = var.domain_name == "" ? 0 : 1
  name  = var.domain_name
}