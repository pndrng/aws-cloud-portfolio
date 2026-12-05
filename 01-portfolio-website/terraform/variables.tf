variable "region" {
  description = "Main AWS region for S3, Lambda, DynamoDB and API Gateway."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix for resource names and the 'project' tag."
  type        = string
  default     = "portfolio-website"
}

variable "domain_name" {
  description = "Apex domain. Its DNS is moved to Route 53 by pointing the registrar (Wix) at the name servers this creates."
  type        = string
  default     = "pandurangabp.in"
}

variable "github_repo" {
  description = "GitHub repository (owner/name) allowed to deploy the site through OIDC."
  type        = string
  default     = "pndrng/aws-cloud-portfolio"
}

variable "github_branch" {
  description = "Only workflows running on this branch can assume the deploy role."
  type        = string
  default     = "main"
}

variable "create_github_oidc_provider" {
  description = "Set to false if the GitHub OIDC provider already exists in this AWS account."
  type        = bool
  default     = true
}

variable "budget_alert_email" {
  description = "Email for AWS Budgets alerts. Set it in terraform.tfvars, which is git-ignored."
  type        = string
}

variable "monthly_budget_usd" {
  description = "Monthly spend limit (USD) that triggers budget alerts."
  type        = string
  default     = "5"
}
