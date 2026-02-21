# =============================================================================
# Root Module
# Orchestrates networking, compute, and database modules
# =============================================================================

# -----------------------------------------------------------------------------
# Networking Module
# Creates VPC, subnets, gateways, route tables, and security groups
# -----------------------------------------------------------------------------
module "networking" {
  source = "./modules/networking"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = local.azs
  tags                 = local.common_tags
}

# -----------------------------------------------------------------------------
# Compute Module
# Creates EC2 instances via ASG, ALB, and launch template
# -----------------------------------------------------------------------------
module "compute" {
  source = "./modules/compute"

  name_prefix       = local.name_prefix
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  web_sg_id         = module.networking.web_sg_id
  app_sg_id         = module.networking.app_sg_id
  instance_type     = var.instance_type
  min_instances     = var.min_instances
  max_instances     = var.max_instances
  desired_instances = var.desired_instances
  environment       = terraform.workspace
  tags              = local.common_tags
}

# -----------------------------------------------------------------------------
# Database Module
# Creates RDS PostgreSQL instance with subnet group
# -----------------------------------------------------------------------------
module "database" {
  source = "./modules/database"

  name_prefix            = local.name_prefix
  private_subnet_ids     = module.networking.private_subnet_ids
  db_sg_id               = module.networking.db_sg_id
  db_instance_class      = var.db_instance_class
  db_allocated_storage   = var.db_allocated_storage
  db_engine_version      = var.db_engine_version
  db_name                = var.db_name
  db_username            = var.db_username
  db_password            = var.db_password
  db_multi_az            = var.db_multi_az
  db_backup_retention    = var.db_backup_retention_period
  db_deletion_protection = var.db_deletion_protection
  is_production          = local.is_production
  tags                   = local.common_tags
}
