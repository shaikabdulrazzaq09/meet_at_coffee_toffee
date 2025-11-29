# Copy this file to terraform.tfvars and fill in your values

project_name       = "meetatcoffeetoffee"
environment        = "development"
aws_region         = "us-west-2"
vpc_cidr           = "10.0.0.0/16"
availability_zones = ["us-west-2a", "us-west-2b"]

# SSH Configuration
ssh_key_name = "coffeetoffee-webapp-key"  # Replace with your AWS key pair name
my_ip        = "68.197.66.212/32"          # Replace with your public IP

# Instance Types
bastion_instance_type = "t2.micro"
web_instance_type     = "t2.micro"
app_instance_type     = "t2.micro"

# Web Tier Auto Scaling
web_min_size         = 2
web_max_size         = 5
web_desired_capacity = 2

# App Tier Auto Scaling
app_min_size         = 2
app_max_size         = 5
app_desired_capacity = 2

# Database Configuration
db_name                    = "coffeetoffeedb"
db_username                = "razzaq"
db_password                = "AbdulRazzaqShaik123!"  # CHANGE THIS!
db_instance_class          = "db.t3.micro"
db_allocated_storage       = 20
db_engine_version          = "17.7"
db_multi_az                = false  # Set to true for production
db_backup_retention_period = 7
db_skip_final_snapshot     = true   # Set to false for production


# # ========================================
# # NETWORK LOAD BALANCER (NLB) - NEW
# # ========================================

# # Enable/Disable NLB
# # Set to true to add high-performance NLB alongside existing ALB
# enable_web_nlb = true  # Change to 'true' to enable NLB
# enable_app_nlb = false  # Internal NLB for app tier

# # Web NLB Configuration
# nlb_web_target_port   = 8080  # Port on Tomcat servers
# nlb_web_listener_port = 80    # Port clients connect to

# # App NLB Configuration (if enable_app_nlb = true)
# nlb_app_target_port   = 8080
# nlb_app_listener_port = 8080

# # NLB Features
# nlb_enable_static_ips  = false  # Set true for static Elastic IPs
# nlb_preserve_client_ip = true   # Preserve original client IP

# # TLS/HTTPS for NLB (optional)
# # Provide ACM certificate ARN to enable HTTPS on NLB
# nlb_certificate_arn = ""  # Example: "arn:aws:acm:us-east-1:123456789:certificate/xxx"
# nlb_tls_listener_port = 443

# ========================================
# NOTES
# ========================================

# 1. SSH Key Pair:
#    - Must exist in AWS EC2 console before running terraform
#    - Create at: EC2 → Key Pairs → Create key pair
#
# 2. Your IP Address:
#    - Find it: curl ifconfig.me
#    - Must include /32 (e.g., "203.0.113.45/32")
#    - Required for SSH access to bastion
#
# 3. Database Password:
#    - Create a strong password (min 8 chars)
#    - Include uppercase, lowercase, numbers, symbols
#    - Avoid: @ / " or spaces
#
# 4. Network Load Balancer (NLB):
#    - Set enable_web_nlb=true to add NLB alongside ALB
#    - Use NLB for: high performance, static IPs, TCP/UDP
#    - Use ALB for: HTTP routing, path-based rules
#    - Both can coexist for different traffic types
#
# 5. NLB Static IPs:
#    - Set nlb_enable_static_ips=true for fixed IPs
#    - Useful for: firewall whitelisting, external integrations
#    - Additional cost: ~$3.60/month per IP
#
# 6. Multi-AZ:
#    - Set db_multi_az=true for high availability
#    - Doubles database cost but provides failover
#
# 7. Cost Estimates:
#    - Base (ALB only): $80-150/month
#    - With NLB: +$16-50/month
#    - With Static IPs: +$7/month
#    - With Multi-AZ DB: +$30-80/month
