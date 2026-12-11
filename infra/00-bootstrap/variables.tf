variable "project" {
  description = "Short project name, used as a prefix for resource names"
  type        = string
  default     = "aws-devops-platform"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,24}$", var.project))
    error_message = "Use 3-24 lowercase letters, digits or hyphens."
  }
}

variable "region" {
  description = "The AWS region this project uses"
  type        = string
  default     = "ap-south-1"
}

variable "github_owner" {
  description = "GitHub username or organization that owns the repo"
  type        = string
}

variable "github_repo" {
  description = "Name of the project repository"
  type        = string
  default     = "aws-devops-platform"
}

variable "ecr_repositories" {
  description = "Container image repositories to create, one per service"
  type        = list(string)
  default     = ["frontend", "api"]
}

variable "alert_email" {
  description = "Email address for budget and cost anomaly alerts"
  type        = string
}

variable "monthly_budget_usd" {
  description = "Monthly budget in USD for alert thresholds"
  type        = number
  default     = 35
}


variable "domain_name" {
  description = "Your domain (e.g. myname.xyz); leave empty to skip the Route 53 zone"
  type        = string
  default     = ""
}
variable "github_owner_id" {
  description = "Numeric GitHub owner ID (immutable OIDC subject)"
  type        = number
}

variable "github_repo_id" {
  description = "Numeric GitHub repository ID (immutable OIDC subject)"
  type        = number
}
variable "create_anomaly_monitor" {
  description = "Set to true only if the account has no Cost Anomaly Detection service monitor"
  type        = bool
  default     = false
}