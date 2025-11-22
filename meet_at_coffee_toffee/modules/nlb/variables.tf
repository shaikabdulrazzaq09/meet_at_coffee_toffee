variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for NLB"
  type        = list(string)
}

variable "internal" {
  description = "Whether the NLB is internal or internet-facing"
  type        = bool
  default     = false
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection for NLB"
  type        = bool
  default     = false
}

variable "enable_cross_zone_load_balancing" {
  description = "Enable cross-zone load balancing"
  type        = bool
  default     = true
}

variable "target_port" {
  description = "Port for target group"
  type        = number
  default     = 80
}

variable "listener_port" {
  description = "Port for NLB listener"
  type        = number
  default     = 80
}

variable "deregistration_delay" {
  description = "Deregistration delay in seconds"
  type        = number
  default     = 30
}

variable "preserve_client_ip" {
  description = "Preserve client IP address"
  type        = bool
  default     = true
}

variable "health_check_healthy_threshold" {
  description = "Number of consecutive health checks before marking healthy"
  type        = number
  default     = 3
}

variable "health_check_unhealthy_threshold" {
  description = "Number of consecutive health checks before marking unhealthy"
  type        = number
  default     = 3
}

variable "health_check_interval" {
  description = "Interval between health checks in seconds"
  type        = number
  default     = 30
}

variable "health_check_protocol" {
  description = "Protocol for health checks (TCP or HTTP)"
  type        = string
  default     = "TCP"
}

variable "health_check_port" {
  description = "Port for health checks"
  type        = string
  default     = ""
}

variable "certificate_arn" {
  description = "ARN of ACM certificate for TLS listener"
  type        = string
  default     = ""
}

variable "tls_listener_port" {
  description = "Port for TLS listener"
  type        = number
  default     = 443
}

variable "ssl_policy" {
  description = "SSL policy for TLS listener"
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "enable_static_ips" {
  description = "Enable static Elastic IPs for NLB"
  type        = bool
  default     = false
}
