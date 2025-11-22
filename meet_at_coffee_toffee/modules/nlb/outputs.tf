output "nlb_id" {
  description = "ID of the Network Load Balancer"
  value       = aws_lb.nlb.id
}

output "nlb_arn" {
  description = "ARN of the Network Load Balancer"
  value       = aws_lb.nlb.arn
}

output "nlb_dns_name" {
  description = "DNS name of the Network Load Balancer"
  value       = aws_lb.nlb.dns_name
}

output "nlb_zone_id" {
  description = "Zone ID of the Network Load Balancer"
  value       = aws_lb.nlb.zone_id
}

output "tcp_target_group_arn" {
  description = "ARN of the TCP target group"
  value       = aws_lb_target_group.tcp.arn
}

output "tcp_target_group_id" {
  description = "ID of the TCP target group"
  value       = aws_lb_target_group.tcp.id
}

output "static_ips" {
  description = "List of static Elastic IPs (if enabled)"
  value       = var.enable_static_ips ? aws_eip.nlb[*].public_ip : []
}
