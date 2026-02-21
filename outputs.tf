# =============================================================================
# Root Outputs
# Critical resource identifiers exposed for consumption
# =============================================================================

# -----------------------------------------------------------------------------
# General
# -----------------------------------------------------------------------------

output "workspace" {
  description = "Current Terraform workspace"
  value       = terraform.workspace
}

output "name_prefix" {
  description = "Naming prefix used for all resources"
  value       = local.name_prefix
}

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.networking.private_subnet_ids
}

# -----------------------------------------------------------------------------
# Compute
# -----------------------------------------------------------------------------

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.compute.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.compute.alb_zone_id
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = module.compute.asg_name
}

# -----------------------------------------------------------------------------
# Database
# -----------------------------------------------------------------------------

output "db_endpoint" {
  description = "Connection endpoint for the RDS instance"
  value       = module.database.db_endpoint
}

output "db_port" {
  description = "Port of the RDS instance"
  value       = module.database.db_port
}

output "db_name" {
  description = "Name of the database"
  value       = module.database.db_name
}

output "db_connection_string" {
  description = "PostgreSQL connection string (without password)"
  value       = module.database.db_connection_string
  sensitive   = true
}
