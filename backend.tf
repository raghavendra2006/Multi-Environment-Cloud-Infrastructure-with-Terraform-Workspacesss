# =============================================================================
# Remote Backend Configuration
# S3 for state storage + DynamoDB for state locking
# Terraform automatically prefixes the key with env:/<workspace>/
# =============================================================================

terraform {
  backend "s3" {
    bucket         = "terraform-multi-env-state-bucket"
    key            = "infrastructure/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"

    # Workspace-aware: Terraform stores state in:
    #   s3://terraform-multi-env-state-bucket/env:/<workspace>/infrastructure/terraform.tfstate
  }
}
