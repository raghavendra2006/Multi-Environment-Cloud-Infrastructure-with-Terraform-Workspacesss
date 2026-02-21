# =============================================================================
# Local Values
# Computed values using terraform.workspace for dynamic naming and config
# =============================================================================

locals {
  # Dynamic name prefix incorporating workspace
  name_prefix = "${var.project_name}-${terraform.workspace}"

  # Common tags applied to all resources
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = terraform.workspace
      ManagedBy   = "Terraform"
      Workspace   = terraform.workspace
    },
    var.extra_tags
  )

  # Environment-specific feature flags
  is_production = terraform.workspace == "production"
  is_staging    = terraform.workspace == "staging"
  is_dev        = terraform.workspace == "dev"

  # Environment tier for resource sizing decisions
  env_tier = {
    dev        = "small"
    staging    = "medium"
    production = "large"
  }

  current_tier = lookup(local.env_tier, terraform.workspace, "small")

  # Availability zones (use first 2 AZs in the region)
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}

# Data source for available AZs
data "aws_availability_zones" "available" {
  state = "available"
}
