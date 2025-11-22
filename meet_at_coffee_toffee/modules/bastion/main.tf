# Get latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Bastion Host EC2 Instance
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
  key_name               = var.ssh_key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y

              # Install PostgreSQL client for database access
              amazon-linux-extras enable postgresql14
              yum install -y postgresql

              # Install useful tools
              yum install -y htop telnet nc git

              # Configure SSH
              echo "Host *" >> /home/ec2-user/.ssh/config
              echo "  StrictHostKeyChecking no" >> /home/ec2-user/.ssh/config
              echo "  UserKnownHostsFile=/dev/null" >> /home/ec2-user/.ssh/config
              chown ec2-user:ec2-user /home/ec2-user/.ssh/config
              chmod 600 /home/ec2-user/.ssh/config

              # Create welcome message
              cat > /etc/motd <<'MOTD'

              ╔════════════════════════════════════════════════════════════╗
              ║                                                            ║
              ║           BASTION HOST - ${var.project_name}               ║
              ║                                                            ║
              ║  This is a secure gateway to access private resources.    ║
              ║                                                            ║
              ║  From here you can:                                       ║
              ║    • SSH to application servers                           ║
              ║    • Connect to the PostgreSQL database                   ║
              ║    • Troubleshoot private resources                       ║
              ║                                                            ║
              ║  Security: Only SSH (port 22) is allowed from your IP     ║
              ║                                                            ║
              ╚════════════════════════════════════════════════════════════╝

MOTD

              echo "Bastion host setup completed!"
              EOF

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-bastion-host"
    Type = "Bastion"
  }
}

# Elastic IP for Bastion (optional but recommended)
resource "aws_eip" "bastion" {
  instance = aws_instance.bastion.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-bastion-eip"
  }

  depends_on = [aws_instance.bastion]
}
