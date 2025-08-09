# variables.tf - GitLab EKS Deployment Variables (Free Tier Optimized)

# Basic Configuration
variable "prefix" {
  description = "Prefix for all resource names"
  type        = string
  default     = "gitlab"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{2,29}$", var.prefix))
    error_message = "The prefix must be all lowercase alphanumeric characters, between 3 and 30 characters in length."
  }
}

variable "geo_site" {
  description = "Geo site identifier (primary/secondary)"
  type        = string
  default     = "primary"
}

variable "geo_deployment" {
  description = "Deployment identifier for Geo"
  type        = string
  default     = "myeks"
}

variable "rds_postgres_password" {
  description = "Password for RDS PostgreSQL"
  type        = string
  sensitive   = true
}

variable "elasticache_redis_password" {
  description = "Password for ElastiCache Redis"
  type        = string
  sensitive   = true
}

# AWS Configuration
variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"  # Free tier eligible
}

variable "aws_profile" {
  description = "AWS CLI profile"
  type        = string
  default     = "gitlab-admin"
}

# Backend Configuration (for reference, not used in module)
variable "terraform_state_bucket" {
  description = "S3 bucket for Terraform state"
  type        = string
}

variable "terraform_lock_table" {
  description = "DynamoDB table for state locking"
  type        = string
}

# Network Configuration
variable "vpc_cidr_block" {
  description = "CIDR block for VPC"
  type        = string
  default     = "172.31.0.0/16"  # Default VPC CIDR to avoid conflicts
}

variable "subnet_pub_count" {
  description = "Number of public subnets (minimum 2 for EKS)"
  type        = number
  default     = 2  # Minimum for EKS across AZs
}

variable "subnet_priv_count" {
  description = "Number of private subnets"
  type        = number
  default     = 2  # EKS worker nodes in private subnets
}

# EKS Node Configuration (Free Tier Optimized)
variable "eks_node_count" {
  description = "Number of EKS worker nodes for webservice"
  type        = number
  default     = 2  # Minimum for HA GitLab deployment
}

variable "eks_node_type" {
  description = "EKS node instance type"
  type        = string
  default     = "t3.medium"  # Minimum recommended for GitLab workloads
}

variable "eks_node_count_min" {
  description = "Minimum number of EKS nodes"
  type        = number
  default     = 1  # Cost optimization
}

variable "eks_node_count_max" {
  description = "Maximum number of EKS nodes"
  type        = number
  default     = 5  # Allow scaling for higher environments
}

# RDS Configuration (Free Tier Optimized)
variable "rds_postgres_instance_type" {
  description = "RDS PostgreSQL instance type"
  type        = string
  default     = "db.t3.micro"  # Free tier eligible
}

variable "rds_postgres_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20  # Free tier includes 20GB
}

variable "rds_postgres_max_allocated_storage" {
  description = "RDS max allocated storage for autoscaling"
  type        = number
  default     = 100  # Allow growth for higher environments
}

variable "rds_postgres_multi_az" {
  description = "Enable RDS Multi-AZ (costs extra)"
  type        = bool
  default     = false  # Disable for cost savings in sandbox
}

variable "rds_postgres_backup_retention_period" {
  description = "RDS backup retention in days"
  type        = number
  default     = 7  # Free tier includes backups
}

# ElastiCache Configuration (Free Tier Optimized)
variable "elasticache_redis_node_type" {
  description = "ElastiCache Redis node type"
  type        = string
  default     = "cache.t3.micro"  # Free tier eligible
}

variable "elasticache_redis_num_cache_clusters" {
  description = "Number of Redis cache clusters"
  type        = number
  default     = 1  # Single node for cost savings
}

# Environment Scaling Configuration
variable "environment_size" {
  description = "Environment size: minimal, small, medium, large"
  type        = string
  default     = "minimal"
  
  validation {
    condition     = contains(["minimal", "small", "medium", "large"], var.environment_size)
    error_message = "Environment size must be one of: minimal, small, medium, large."
  }
}

# Tags for resource management and cost tracking
variable "default_tags" {
  description = "Default tags for all resources"
  type        = map(string)
  default = {
    Environment   = "sandbox"
    Project       = "GitLab-EKS"
    ManagedBy     = "Terraform-GET"
    CostCenter    = "Development"
    Architecture  = "CloudNativeHybrid"
  }
}
