# =============================================================================
# Compute Module - Input Variables
# =============================================================================

variable "name_prefix" {
  description = "Prefix for resource names (includes workspace)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of the public subnets for ALB and ASG"
  type        = list(string)
}

variable "web_sg_id" {
  description = "Security group ID for the ALB (web tier)"
  type        = string
}

variable "app_sg_id" {
  description = "Security group ID for EC2 instances (app tier)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "min_instances" {
  description = "Minimum number of instances in the ASG"
  type        = number
  default     = 1
}

variable "max_instances" {
  description = "Maximum number of instances in the ASG"
  type        = number
  default     = 2
}

variable "desired_instances" {
  description = "Desired number of instances in the ASG"
  type        = number
  default     = 1
}

variable "environment" {
  description = "Environment name (workspace name)"
  type        = string
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
