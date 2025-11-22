variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "meet-at-coffee-toffee"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b"]
}

variable "ssh_key_name" {
  description = "Name of the SSH key pair"
  type        = string
}

variable "my_ip" {
  description = "Your IP address for SSH access to bastion (in CIDR format, e.g., 1.2.3.4/32)"
  type        = string
}

# Bastion Configuration
variable "bastion_instance_type" {
  description = "Instance type for bastion host"
  type        = string
  default     = "t2.micro"
}

# Web Tier Configuration
variable "web_instance_type" {
  description = "Instance type for web tier"
  type        = string
  default     = "t2.micro"
}

variable "web_min_size" {
  description = "Minimum number of web tier instances"
  type        = number
  default     = 2
}

variable "web_max_size" {
  description = "Maximum number of web tier instances"
  type        = number
  default     = 5
}

variable "web_desired_capacity" {
  description = "Desired number of web tier instances"
  type        = number
  default     = 2
}

variable "web_health_check_path" {
  description = "Health check path for web tier"
  type        = string
  default     = "/"
}

# Application Tier Configuration
variable "app_instance_type" {
  description = "Instance type for application tier"
  type        = string
  default     = "t2.micro"
}

variable "app_min_size" {
  description = "Minimum number of app tier instances"
  type        = number
  default     = 2
}

variable "app_max_size" {
  description = "Maximum number of app tier instances"
  type        = number
  default     = 5
}

variable "app_desired_capacity" {
  description = "Desired number of app tier instances"
  type        = number
  default     = 2
}

variable "app_health_check_path" {
  description = "Health check path for app tier"
  type        = string
  default     = "/health"
}

# Database Configuration
variable "db_name" {
  description = "Name of the database"
  type        = string
  default     = "coffeetoffeedb"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "Instance class for RDS"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Allocated storage for RDS in GB"
  type        = number
  default     = 20
}

variable "db_engine_version" {
  description = "PostgreSQL engine version"
  type        = string
  default     = "17.7"
}

variable "db_multi_az" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "db_backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot when destroying"
  type        = bool
  default     = true
}


# # ========================================
# # NETWORK LOAD BALANCER CONFIGURATION (NEW)
# # ========================================

# # Enable/Disable NLB
# variable "enable_web_nlb" {
#   description = "Enable Network Load Balancer for web tier"
#   type        = bool
#   default     = false
# }

# variable "enable_app_nlb" {
#   description = "Enable Network Load Balancer for app tier (internal)"
#   type        = bool
#   default     = false
# }

# # Web NLB Configuration
# variable "nlb_web_target_port" {
#   description = "Target port for web NLB"
#   type        = number
#   default     = 8080
# }

# variable "nlb_web_listener_port" {
#   description = "Listener port for web NLB"
#   type        = number
#   default     = 80
# }

# # App NLB Configuration
# variable "nlb_app_target_port" {
#   description = "Target port for app NLB"
#   type        = number
#   default     = 8080
# }

# variable "nlb_app_listener_port" {
#   description = "Listener port for app NLB"
#   type        = number
#   default     = 8080
# }

# # NLB Features
# variable "nlb_enable_static_ips" {
#   description = "Enable static Elastic IPs for NLB"
#   type        = bool
#   default     = false
# }

# variable "nlb_preserve_client_ip" {
#   description = "Preserve client IP addresses"
#   type        = bool
#   default     = true
# }

# # TLS/HTTPS Configuration for NLB
# variable "nlb_certificate_arn" {
#   description = "ARN of ACM certificate for TLS listener (leave empty to disable HTTPS)"
#   type        = string
#   default     = ""
# }

# variable "nlb_tls_listener_port" {
#   description = "Port for TLS/HTTPS listener"
#   type        = number
#   default     = 443
# }
