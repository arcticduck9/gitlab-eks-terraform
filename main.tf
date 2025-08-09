# main.tf - Terraform configuration and AWS provider
terraform {
  required_version = ">= 1.3.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.16"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.8"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  backend "s3" {
    # These values will be provided via backend-config or environment variables
    # bucket         = var.terraform_state_bucket      # Can't use vars in backend
    # key            = "environments/myeks/terraform.tfstate"
    # region         = var.aws_region                   # Can't use vars in backend
    # dynamodb_table = var.terraform_lock_table        # Can't use vars in backend
    encrypt        = true
  }
}

# AWS Provider Configuration
provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = var.default_tags
  }
}

# Data source to get current AWS caller identity
data "aws_caller_identity" "current" {}

# Data source to get available AZs
data "aws_availability_zones" "available" {
  state = "available"
}
