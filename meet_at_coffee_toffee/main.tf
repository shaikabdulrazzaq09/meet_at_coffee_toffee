# Provider configuration
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_name       = var.project_name
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
}

# Security Groups Module
module "security_groups" {
  source = "./modules/security_groups"

  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id
  vpc_cidr     = var.vpc_cidr
  my_ip        = var.my_ip
}

# Bastion Host Module
module "bastion" {
  source = "./modules/bastion"

  project_name         = var.project_name
  subnet_id            = module.vpc.public_subnet_ids[0]
  security_group_id    = module.security_groups.bastion_sg_id
  ssh_key_name         = var.ssh_key_name
  instance_type        = var.bastion_instance_type
}

# Web Tier Module
module "web_tier" {
  source = "./modules/web_tier"

  project_name           = var.project_name
  vpc_id                 = module.vpc.vpc_id
  public_subnet_ids      = module.vpc.public_subnet_ids
  web_sg_id              = module.security_groups.web_sg_id
  ssh_key_name           = var.ssh_key_name
  instance_type          = var.web_instance_type
  min_size               = var.web_min_size
  max_size               = var.web_max_size
  desired_capacity       = var.web_desired_capacity
  health_check_path      = var.web_health_check_path
}

# Application Tier Module
module "app_tier" {
  source = "./modules/app_tier"

  project_name           = var.project_name
  vpc_id                 = module.vpc.vpc_id
  private_subnet_ids     = module.vpc.app_subnet_ids
  app_sg_id              = module.security_groups.app_sg_id
  ssh_key_name           = var.ssh_key_name
  instance_type          = var.app_instance_type
  min_size               = var.app_min_size
  max_size               = var.app_max_size
  desired_capacity       = var.app_desired_capacity
  health_check_path      = var.app_health_check_path
  db_endpoint            = module.database_tier.db_endpoint
  db_name                = var.db_name
  db_username            = var.db_username
  db_password            = var.db_password
}

# Database Tier Module
module "database_tier" {
  source = "./modules/database_tier"

  project_name              = var.project_name
  db_subnet_ids             = module.vpc.db_subnet_ids
  db_sg_id                  = module.security_groups.db_sg_id
  db_name                   = var.db_name
  db_username               = var.db_username
  db_password               = var.db_password
  db_instance_class         = var.db_instance_class
  db_allocated_storage      = var.db_allocated_storage
  db_engine_version         = var.db_engine_version
  db_multi_az               = var.db_multi_az
  db_backup_retention_period = var.db_backup_retention_period
  db_skip_final_snapshot    = var.db_skip_final_snapshot
}

# # ========================================
# # NETWORK LOAD BALANCER (NEW)
# # ========================================

# # Web Tier NLB (Internet-facing)
# module "web_nlb" {
#   count  = var.enable_web_nlb ? 1 : 0
#   source = "./modules/nlb"

#   project_name = var.project_name
#   vpc_id       = module.vpc.vpc_id
#   subnet_ids   = module.vpc.public_subnet_ids

#   # Internet-facing NLB for web tier
#   internal = true

#   # TCP configuration
#   target_port   = var.nlb_web_target_port
#   listener_port = var.nlb_web_listener_port

#   # Health check settings
#   health_check_protocol            = "TCP"
#   health_check_healthy_threshold   = 3
#   health_check_unhealthy_threshold = 3
#   health_check_interval            = 30

#   # Performance settings
#   enable_cross_zone_load_balancing = true
#   preserve_client_ip               = var.nlb_preserve_client_ip

#   # Optional: Static IPs
#   enable_static_ips = var.nlb_enable_static_ips

#   # Optional: TLS/HTTPS
#   certificate_arn   = var.nlb_certificate_arn
#   tls_listener_port = var.nlb_tls_listener_port
# }

# # Internal NLB for App Tier (Optional)
# module "app_nlb" {
#   count  = var.enable_app_nlb ? 1 : 0
#   source = "./modules/nlb"

#   project_name = "${var.project_name}-app"
#   vpc_id       = module.vpc.vpc_id
#   subnet_ids   = module.vpc.app_subnet_ids

#   # Internal NLB
#   internal = true

#   # TCP configuration for app tier
#   target_port   = var.nlb_app_target_port
#   listener_port = var.nlb_app_listener_port

#   # Health check
#   health_check_protocol            = "TCP"
#   health_check_healthy_threshold   = 2
#   health_check_unhealthy_threshold = 2
#   health_check_interval            = 10

#   # Performance settings
#   enable_cross_zone_load_balancing = true
#   preserve_client_ip               = true
# }

# # Attach Web NLB to existing Web Tier ASG (if NLB enabled)
# resource "aws_autoscaling_attachment" "web_nlb" {
#   count = var.enable_web_nlb ? 1 : 0

#   autoscaling_group_name = module.web_tier.asg_name
#   lb_target_group_arn    = module.web_nlb[0].tcp_target_group_arn
# }

# # Attach App NLB to existing App Tier ASG (if NLB enabled)
# resource "aws_autoscaling_attachment" "app_nlb" {
#   count = var.enable_app_nlb ? 1 : 0

#   autoscaling_group_name = module.app_tier.asg_name
#   lb_target_group_arn    = module.app_nlb[0].tcp_target_group_arn
# }
