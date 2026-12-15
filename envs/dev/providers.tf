variable "ci" {
  type        = bool
  default     = false
  description = "Skip AWS credential validation (CI plan-only mode)"
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Repository  = "aws-devsecops-infra"
      Environment = var.environment
    }
  }
  skip_credentials_validation = var.ci
  skip_requesting_account_id  = var.ci
  skip_metadata_api_check     = var.ci
}
