terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  # Remote state would normally live in an encrypted, versioned S3 bucket
  # with state locking. Left out so the pipeline can validate without AWS
  # credentials. See README "What I'd add next".
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Owner       = "brian-cook"
    }
  }
}
