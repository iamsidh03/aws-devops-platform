output "tfstate_bucket" {
  description = "State bucket for every layer's backend.hcl"
  value       = aws_s3_bucket.tfstate.bucket
}

output "ecr_repository_urls" {
  description = "Image repository URL per service"
  value       = { for name, repo in aws_ecr_repository.this : name => repo.repository_url }
}

output "github_role_arns" {
  description = "IAM role ARNs for GitHub Actions"
  value       = { for name, role in aws_iam_role.github : name => role.arn }
}

output "route53_zone_id" {
  description = "Hosted zone ID (null if no domain)"
  value       = try(aws_route53_zone.main[0].zone_id, null)
}

output "route53_name_servers" {
  description = "Set these at your domain registrar"
  value       = try(aws_route53_zone.main[0].name_servers, [])
}