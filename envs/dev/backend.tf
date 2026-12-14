# TODO(M2): enable remote state. Plan: S3 (versioned, encrypted) + DynamoDB lock.
#
# terraform {
#   backend "s3" {
#     bucket         = "<tf-state-bucket>"   # var.tf_state_bucket
#     key            = "<env>/terraform.tfstate"
#     region         = "eu-west-2"
#     dynamodb_table = "terraform-state-lock"
#     encrypt        = true
#   }
# }
