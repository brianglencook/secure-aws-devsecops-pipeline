variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Short name used as a prefix for every resource."
  type        = string
  default     = "secure-pipeline"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.project_name))
    error_message = "project_name must be 3-30 characters: lowercase letters, numbers and hyphens."
  }
}

variable "environment" {
  description = "Deployment environment (dev, stage or prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be dev, stage or prod."
  }
}

variable "log_retention_days" {
  description = "How long to keep CloudTrail logs in CloudWatch."
  type        = number
  default     = 365
}

variable "alert_email" {
  description = "Email address subscribed to security alerts. Leave empty to skip the subscription."
  type        = string
  default     = ""
}
