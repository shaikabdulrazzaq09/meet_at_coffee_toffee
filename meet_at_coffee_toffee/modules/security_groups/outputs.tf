output "web_sg_id" {
  description = "Web tier security group ID"
  value       = aws_security_group.web.id
}

output "app_sg_id" {
  description = "App tier security group ID"
  value       = aws_security_group.app.id
}

output "db_sg_id" {
  description = "Database tier security group ID"
  value       = aws_security_group.db.id
}

output "bastion_sg_id" {
  description = "Bastion host security group ID"
  value       = aws_security_group.bastion.id
}
