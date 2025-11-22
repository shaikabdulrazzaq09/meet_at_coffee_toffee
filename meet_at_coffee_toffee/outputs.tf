output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "web_alb_dns" {
  description = "DNS name of the web tier load balancer"
  value       = module.web_tier.alb_dns_name
}

output "web_alb_zone_id" {
  description = "Zone ID of the web tier load balancer"
  value       = module.web_tier.alb_zone_id
}

output "app_alb_dns" {
  description = "DNS name of the app tier load balancer"
  value       = module.app_tier.alb_dns_name
}

output "bastion_public_ip" {
  description = "Public IP of the bastion host"
  value       = module.bastion.public_ip
}

output "db_endpoint" {
  description = "Database endpoint"
  value       = module.database_tier.db_endpoint
}

output "db_port" {
  description = "Database port"
  value       = module.database_tier.db_port
}

output "connection_instructions" {
  description = "Instructions for accessing the infrastructure"
  value = <<-EOT

    ===== 3-Tier Application Deployed Successfully! =====

    Web Application URL:
      http://${module.web_tier.alb_dns_name}

    Bastion Host Access:
      ssh -A ec2-user@${module.bastion.public_ip}

    Database Connection (from app servers):
      Host: ${module.database_tier.db_endpoint}
      Port: ${module.database_tier.db_port}
      Database: ${var.db_name}
      Username: ${var.db_username}

    To SSH to private instances:
      1. Add your key: ssh-add /path/to/your-key.pem
      2. Connect to bastion: ssh -A ec2-user@${module.bastion.public_ip}
      3. From bastion, SSH to private instances using their private IPs

    ===================================================
  EOT
}


# # ========================================
# # NETWORK LOAD BALANCER OUTPUTS (NEW)
# # ========================================

# # Web NLB Outputs
# output "web_nlb_dns" {
#   description = "DNS name of the web Network Load Balancer"
#   value       = var.enable_web_nlb ? module.web_nlb[0].nlb_dns_name : null
# }

# output "web_nlb_arn" {
#   description = "ARN of the web Network Load Balancer"
#   value       = var.enable_web_nlb ? module.web_nlb[0].nlb_arn : null
# }

# output "web_nlb_zone_id" {
#   description = "Zone ID of the web NLB"
#   value       = var.enable_web_nlb ? module.web_nlb[0].nlb_zone_id : null
# }

# output "web_nlb_static_ips" {
#   description = "Static Elastic IPs of web NLB (if enabled)"
#   value       = var.enable_web_nlb ? module.web_nlb[0].static_ips : []
# }

# # App NLB Outputs
# output "app_nlb_dns" {
#   description = "DNS name of the app Network Load Balancer"
#   value       = var.enable_app_nlb ? module.app_nlb[0].nlb_dns_name : null
# }

# output "app_nlb_arn" {
#   description = "ARN of the app Network Load Balancer"
#   value       = var.enable_app_nlb ? module.app_nlb[0].nlb_arn : null
# }

# # ========================================
# # ACCESS INFORMATION
# # ========================================

# output "access_instructions" {
#   description = "Instructions for accessing the infrastructure"
#   value = <<-EOT

#   ╔════════════════════════════════════════════════════════════════════╗
#   ║        AWS 3-TIER ARCHITECTURE - ACCESS INFORMATION                ║
#   ╚════════════════════════════════════════════════════════════════════╝

#   📊 LOAD BALANCERS:

#   ALB (Application Load Balancer):
#     Web ALB DNS:  ${module.web_tier.alb_dns_name}
#     Web URL:      http://${module.web_tier.alb_dns_name}

#   ${var.enable_web_nlb ? <<-NLB
# NLB (Network Load Balancer):
#     Web NLB DNS:  ${module.web_nlb[0].nlb_dns_name}
#     Web URL:      http://${module.web_nlb[0].nlb_dns_name}${var.nlb_enable_static_ips ? "
#     Static IPs:   ${join(", ", module.web_nlb[0].static_ips)}" : ""}
# NLB
# : "NLB: Not enabled (set enable_web_nlb=true to enable)"}

#   🔐 SSH ACCESS:
#     Bastion Host: ssh -i /path/to/key.pem ec2-user@${module.bastion.public_ip}

#     From Bastion to Web Servers:
#       ssh ec2-user@<private-ip>

#     From Bastion to App Servers:
#       ssh ec2-user@<private-ip>

#   🗄️  DATABASE:
#     Endpoint:     ${module.database_tier.db_endpoint}
#     Database:     ${module.database_tier.db_name}
#     Username:     ${var.db_username}
#     Port:         ${module.database_tier.db_port}

#     Connect from Bastion:
#       PGPASSWORD="<your-password>" psql -h ${module.database_tier.db_address} -U ${var.db_username} -d ${module.database_tier.db_name}

#   📝 NOTES:
#     • Web application accessible via ${var.enable_web_nlb ? "both ALB and NLB" : "ALB"}
#     • Use ALB for HTTP/HTTPS with path routing${var.enable_web_nlb ? "
#     • Use NLB for high-performance TCP/WebSocket" : ""}${var.nlb_enable_static_ips && var.enable_web_nlb ? "
#     • NLB Static IPs can be whitelisted in firewalls" : ""}
#     • All private instances accessible only via Bastion
#     • Database accessible from App Tier and Bastion only

#   ════════════════════════════════════════════════════════════════════
#   EOT
# }
