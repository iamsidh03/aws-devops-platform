output "db_address" {
  description = "RDS endpoint hostname (not secret); goes into DB_HOST"
  value       = aws_db_instance.this.address
}

output "db_port" {
  value = aws_db_instance.this.port
}

output "db_master_secret_arn" {
  description = "Secrets Manager secret holding the master username/password"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}

output "external_secrets_role_arn" {
  value = aws_iam_role.eso.arn
}

output "loki_bucket" {
  value = aws_s3_bucket.loki.bucket
}
