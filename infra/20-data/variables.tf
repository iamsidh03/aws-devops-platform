variable "project" {
  type    = string
  default = "aws-devops-platform"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "postgres_major_version" {
  description = "Major version only; minor versions are patched by AWS (auto_minor_version_upgrade)"
  type        = string
  default     = "18"
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "db_allocated_storage_gb" {
  type    = number
  default = 20
}

variable "db_multi_az" {
  description = "Standby in a second AZ with automatic failover. true for production."
  type        = bool
  default     = false
}

variable "db_backup_retention_days" {
  description = "Daily automated backups kept for point-in-time recovery. The AWS Free plan allows 1; use 7-35 in production."
  type        = number
  default     = 1
}

variable "db_deletion_protection" {
  description = "Must be set to false (and applied) before the database can be destroyed"
  type        = bool
  default     = true
}

variable "eso_namespace" {
  type    = string
  default = "external-secrets"
}

variable "eso_service_account" {
  type    = string
  default = "external-secrets"
}

variable "log_retention_days" {
  description = "How long Loki keeps logs (its compactor deletes older data)"
  type        = number
  default     = 14
}

variable "loki_namespace" {
  type    = string
  default = "logging"
}

variable "loki_service_account" {
  type    = string
  default = "loki"
}
