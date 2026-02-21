# =============================================================================
# Staging Environment Configuration
# =============================================================================
# Usage: terraform workspace select staging
#        terraform plan -var-file="environments/staging.tfvars"
# =============================================================================

# General
environment  = "staging"
project_name = "multi-env-infra"
aws_region   = "us-east-1"

# Networking
vpc_cidr             = "10.1.0.0/16"
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.10.0/24", "10.1.20.0/24"]

# Compute - Medium instances for staging
instance_type     = "t3.small"
min_instances     = 2
max_instances     = 4
desired_instances = 2

# Database - Moderate resources for staging
db_instance_class          = "db.t3.small"
db_allocated_storage       = 50
db_engine_version          = "15.4"
db_name                    = "appdb"
db_username                = "dbadmin"
db_multi_az                = false
db_backup_retention_period = 7
db_deletion_protection     = false

# Tags
extra_tags = {
  CostCenter = "staging"
  Team       = "engineering"
}
