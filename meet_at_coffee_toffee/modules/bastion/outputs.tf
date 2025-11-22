output "instance_id" {
  description = "Bastion instance ID"
  value       = aws_instance.bastion.id
}

output "public_ip" {
  description = "Bastion public IP address"
  value       = aws_eip.bastion.public_ip
}

output "private_ip" {
  description = "Bastion private IP address"
  value       = aws_instance.bastion.private_ip
}

output "public_dns" {
  description = "Bastion public DNS"
  value       = aws_instance.bastion.public_dns
}
