# =============================================================================
# Production Environment Configuration
# =============================================================================
# Usage: terraform workspace select production
#        terraform plan -var-file="environments/production.tfvars"
# =============================================================================

# General
environment  = "production"
project_name = "multi-env-infra"
aws_region   = "us-east-1"

# Networking
vpc_cidr             = "10.2.0.0/16"
public_subnet_cidrs  = ["10.2.1.0/24", "10.2.2.0/24"]
private_subnet_cidrs = ["10.2.10.0/24", "10.2.20.0/24"]

# Compute - Large instances for production
instance_type     = "t3.medium"
min_instances     = 3
max_instances     = 6
desired_instances = 3

# Database - Full resources for production
db_instance_class          = "db.t3.medium"
db_allocated_storage       = 100
db_engine_version          = "15.4"
db_name                    = "appdb"
db_username                = "dbadmin"
db_multi_az                = true
db_backup_retention_period = 30
db_deletion_protection     = true

# Tags
extra_tags = {
  CostCenter = "production"
  Team       = "engineering"
  Compliance = "required"
  BackupTier = "gold"
}
