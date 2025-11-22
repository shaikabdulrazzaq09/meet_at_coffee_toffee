# Network Load Balancer Module
resource "aws_lb" "nlb" {
  name               = "${var.project_name}-nlb"
  internal           = var.internal
  load_balancer_type = "network"
  subnets            = var.subnet_ids

  enable_deletion_protection       = var.enable_deletion_protection
  enable_cross_zone_load_balancing = var.enable_cross_zone_load_balancing

  tags = {
    Name = "${var.project_name}-nlb"
    Type = var.internal ? "Internal" : "Internet-facing"
  }
}

resource "aws_lb_target_group" "tcp" {
  name     = "${var.project_name}-nlb-tcp-tg"
  port     = var.target_port
  protocol = "TCP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = var.health_check_healthy_threshold
    unhealthy_threshold = var.health_check_unhealthy_threshold
    interval            = var.health_check_interval
    protocol            = var.health_check_protocol
    port                = var.health_check_port != "" ? var.health_check_port : "traffic-port"
  }

  deregistration_delay = var.deregistration_delay
  preserve_client_ip   = var.preserve_client_ip

  tags = {
    Name = "${var.project_name}-nlb-tcp-tg"
  }
}

resource "aws_lb_listener" "tcp" {
  load_balancer_arn = aws_lb.nlb.arn
  port              = var.listener_port
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tcp.arn
  }
}

resource "aws_lb_listener" "tls" {
  count = var.certificate_arn != "" ? 1 : 0

  load_balancer_arn = aws_lb.nlb.arn
  port              = var.tls_listener_port
  protocol          = "TLS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tcp.arn
  }
}

resource "aws_eip" "nlb" {
  count  = var.enable_static_ips ? length(var.subnet_ids) : 0
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-nlb-eip-${count.index + 1}"
  }
}
