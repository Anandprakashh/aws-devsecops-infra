provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Repository  = "aws-devsecops-infra"
      Environment = var.environment
    }
  }
}
