# =============================================================================
# Development Environment Configuration
# =============================================================================
# Usage: terraform workspace select dev
#        terraform plan -var-file="environments/dev.tfvars"
# =============================================================================

# General
environment  = "dev"
project_name = "multi-env-infra"
aws_region   = "us-east-1"

# Networking
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]

# Compute - Small instances for development
instance_type     = "t3.micro"
min_instances     = 1
max_instances     = 2
desired_instances = 1

# Database - Minimal resources for development
db_instance_class          = "db.t3.micro"
db_allocated_storage       = 20
db_engine_version          = "15.4"
db_name                    = "appdb"
db_username                = "dbadmin"
db_multi_az                = false
db_backup_retention_period = 1
db_deletion_protection     = false

# Tags
extra_tags = {
  CostCenter = "development"
  Team       = "engineering"
}
