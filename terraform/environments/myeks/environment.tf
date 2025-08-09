# environment.tf - GitLab Cloud Native Hybrid on AWS EKS (Free Tier Optimized)
module "gitlab_ref_arch_aws" {
  source = "../../modules/gitlab_ref_arch_aws"

  # Basic Configuration
  prefix = var.prefix
  geo_site = var.geo_site
  geo_deployment = var.geo_deployment

  # Network Configuration - Create new VPC
  create_network = true
  vpc_cidr_block = var.vpc_cidr_block
  subnet_pub_count = var.subnet_pub_count
  subnet_priv_count = var.subnet_priv_count

  # EKS Cluster Configuration
  eks_version = "1.29"  # Latest stable version
  eks_endpoint_public_access = true
  eks_default_subnet_count = 2

  # EKS Node Pools (Cloud Native GitLab Components)
  
  # Webservice Node Pool (GitLab Rails in Kubernetes)
  webservice_node_pool_count = var.eks_node_count
  webservice_node_pool_instance_type = var.eks_node_type
  webservice_node_pool_min_count = var.eks_node_count_min
  webservice_node_pool_max_count = var.eks_node_count_max
  webservice_node_pool_disk_size = "50"  # Free tier optimized

  # Supporting Node Pool (for other GitLab components)
  supporting_node_pool_count = 1
  supporting_node_pool_instance_type = "t3.small"
  supporting_node_pool_min_count = 1
  supporting_node_pool_max_count = 2
  supporting_node_pool_disk_size = "30"

  # Disable Sidekiq node pool for cost savings (run on webservice nodes)
  sidekiq_node_pool_count = 0

  # VM-based Components (all disabled for EKS deployment)
  gitlab_rails_node_count = 0
  gitaly_node_count = 0
  sidekiq_node_count = 0
  redis_node_count = 0
  postgres_node_count = 0
  pgbouncer_node_count = 0
  haproxy_external_node_count = 0
  haproxy_internal_node_count = 0
  monitor_node_count = 0
  consul_node_count = 0
  praefect_node_count = 0
  praefect_postgres_node_count = 0
  opensearch_vm_node_count = 0

  # Managed Services Configuration

  # RDS PostgreSQL (required for GitLab)
  rds_postgres_instance_type = var.rds_postgres_instance_type
  rds_postgres_allocated_storage = var.rds_postgres_allocated_storage
  rds_postgres_max_allocated_storage = var.rds_postgres_max_allocated_storage
  rds_postgres_multi_az = var.rds_postgres_multi_az
  rds_postgres_backup_retention_period = var.rds_postgres_backup_retention_period
  rds_postgres_username = "gitlab"
  rds_postgres_database_name = "gitlabhq_production"
  rds_postgres_password = var.rds_postgres_password  # Change this!

  # ElastiCache Redis (required for GitLab)
  elasticache_redis_node_count = var.elasticache_redis_num_cache_clusters
  elasticache_redis_instance_type = var.elasticache_redis_node_type
  elasticache_redis_multi_az = false  # Single AZ for cost savings
  elasticache_redis_password = var.elasticache_redis_password  # Change this!

  # Object Storage (S3 buckets for GitLab artifacts, etc.)
  object_storage_buckets = [
    "artifacts", "backups", "dependency-proxy", 
    "lfs", "mr-diffs", "packages", "uploads", "registry"
  ]
  object_storage_prefix = var.prefix
  object_storage_force_destroy = true  # For sandbox environment

  # Load Balancer Configuration
  elb_internal_create = true

  # Security Configuration
  default_allowed_ingress_cidr_blocks = ["0.0.0.0/0"]  # Restrict in production

  # Tags
  custom_tags = var.default_tags
}

# Outputs will be added after we confirm what the module actually provides
# We'll check the module outputs first before referencing them
