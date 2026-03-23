################################################################################
# General
################################################################################

variable "create_elb" {
  description = "Controls whether ELB and all resources will be created"
  type        = bool
  default     = true
}

variable "region" {
  description = "AWS region where ELB will be created"
  type        = string
  # default     = "ap-south-1"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "Environment must be one of: dev, stage, prod."
  }
}

variable "name" {
  description = "Name of the ELB. Auto-generated if null."
  type        = string
  default     = null
}

variable "name_prefix" {
  description = "Prefix name of the ELB. Conflicts with name."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags merged with common tags"
  type        = map(string)
  default     = {}
}

################################################################################
# ELB Core
# EXAM: Classic Load Balancer (ELB) = Layer 4 + Layer 7
# EXAM: ELB = older generation. For new workloads use ALB (Layer 7) or NLB (Layer 4)
# EXAM: ELB vs ALB vs NLB:
#   ELB = Classic, HTTP/HTTPS/TCP, no path-based routing
#   ALB = Application, HTTP/HTTPS, path-based + host-based routing, target groups
#   NLB = Network, TCP/UDP/TLS, ultra-low latency, static IP
################################################################################

variable "internal" {
  description = "Set true for internal (private) ELB, false for internet-facing"
  type        = bool
  default     = false
}

variable "subnets" {
  description = "List of subnet IDs. From rohanmatre-vpc-wrapper output."
  type        = list(string)
  default     = null
}

variable "security_groups" {
  description = "List of security group IDs. From rohanmatre-sg-wrapper output."
  type        = list(string)
  default     = null
}

variable "cross_zone_load_balancing" {
  description = "Enable cross-zone load balancing for even distribution across AZs"
  type        = bool
  default     = true
}

variable "idle_timeout" {
  description = "Seconds a connection can be idle before ELB closes it"
  type        = number
  default     = 60
}

################################################################################
# Listener
# EXAM: ELB listener = port + protocol combination that ELB listens on
# EXAM: For HTTPS listeners, ssl_certificate_id (ACM ARN) is required
# EXAM: Common protocols: HTTP, HTTPS, TCP, SSL
################################################################################

variable "listener" {
  description = "List of listener blocks (lb_port, lb_protocol, instance_port, instance_protocol)"
  type        = list(map(string))
  default = [
    {
      instance_port     = 80
      instance_protocol = "HTTP"
      lb_port           = 80
      lb_protocol       = "HTTP"
    }
  ]
}

################################################################################
# Health Check
# EXAM: Health check target format — PROTOCOL:PORT/PATH
# EXAM: Example: HTTP:80/health or TCP:80
# EXAM: healthy_threshold = consecutive successes before marking healthy
# EXAM: unhealthy_threshold = consecutive failures before marking unhealthy
################################################################################

variable "health_check" {
  description = "Health check configuration block"
  type        = map(string)
  default = {
    target              = "HTTP:80/"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
  }
}

################################################################################
# Connection Draining
# EXAM: Connection draining = ELB waits for in-flight requests before deregistering
# EXAM: Prevents dropped requests during deployments or scale-in
################################################################################

variable "connection_draining" {
  description = "Enable connection draining (wait for in-flight requests before deregistering)"
  type        = bool
  default     = true
}

variable "connection_draining_timeout" {
  description = "Seconds to wait for in-flight requests during connection draining"
  type        = number
  default     = 300
}

################################################################################
# Instances
# EXAM: ELB directly attaches to EC2 instances (unlike ALB which uses target groups)
################################################################################

variable "instances" {
  description = "List of EC2 instance IDs to place in the ELB pool"
  type        = list(string)
  default     = []
}

variable "number_of_instances" {
  description = "Number of instances to attach to ELB"
  type        = number
  default     = 0
}

################################################################################
# Access Logs
# EXAM: Access logs = S3 bucket storing ELB request logs
# EXAM: Useful for auditing, compliance, debugging
################################################################################

variable "access_logs" {
  description = "Access logs configuration (bucket, bucket_prefix, interval, enabled)"
  type        = map(string)
  default     = {}
}
