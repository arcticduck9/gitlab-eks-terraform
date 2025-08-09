GitLab EKS Deployment
This directory contains Terraform configuration for deploying GitLab on AWS EKS using the GitLab Environment Toolkit.
Architecture

GitLab: Cloud Native Hybrid deployment on EKS
Database: RDS PostgreSQL (db.t3.micro)
Cache: ElastiCache Redis (cache.t3.micro)
Compute: EKS with t3.medium worker nodes
Storage: S3 buckets for GitLab object storage

Cost Optimization
This configuration is optimized for AWS Free Tier where possible:

Smallest instance types that support GitLab
Single AZ deployment for managed services
Minimal node counts with auto-scaling

Prerequisites

AWS CLI configured with appropriate credentials
Terraform >= 1.3.0
kubectl for EKS management
S3 bucket and DynamoDB table for Terraform state

Deployment

Set required environment variables:

bashexport TF_VAR_rds_postgres_password="YourSecurePassword"
export TF_VAR_elasticache_redis_password="YourSecureRedisPassword"
export TFSTATE_BUCKET="your-terraform-state-bucket"
export TFSTATE_LOCK_TABLE="your-terraform-lock-table"

Initialize Terraform:

bashterraform init \
  -backend-config="bucket=${TFSTATE_BUCKET}" \
  -backend-config="key=environments/myeks/terraform.tfstate" \
  -backend-config="region=us-east-1" \
  -backend-config="dynamodb_table=${TFSTATE_LOCK_TABLE}"

Plan and apply:

bashterraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
Estimated Costs

EKS Control Plane: ~$73/month
EC2 instances: ~$30-50/month (t3.medium nodes)
RDS: Free tier eligible
ElastiCache: Free tier eligible
Total: ~$100-125/month

Security Notes

Never commit terraform.tfvars or any files containing passwords
Use strong passwords for RDS and Redis
Review security groups before production deployment
