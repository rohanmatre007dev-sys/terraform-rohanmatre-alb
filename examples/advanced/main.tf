################################################################################
# Advanced Example
# Production ELB with HTTPS, HTTP→HTTPS redirect, access logs, EC2 instances
#
# What gets created:
#   - 1 Classic ELB (internet-facing, prod)
#   - HTTP:80 listener (redirect traffic to 443)
#   - HTTPS:443 listener with ACM certificate
#   - Health check on HTTP:80/health
#   - Connection draining (auto in prod via locals)
#   - Access logs to S3
#   - EC2 instances attached to ELB
#
# Prod auto-sets: connection_draining=true, connection_draining_timeout=300
################################################################################

provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source  = "rohanmatre007dev-sys/vpc/rohanmatre"
  version = "1.0.0"

  environment     = "prod"
  cidr            = "10.10.0.0/16"
  public_subnets  = ["10.10.1.0/24", "10.10.2.0/24", "10.10.3.0/24"]
  private_subnets = ["10.10.11.0/24", "10.10.12.0/24", "10.10.13.0/24"]
}

module "sg" {
  source  = "rohanmatre007dev-sys/sg/rohanmatre"
  version = "1.0.0"

  environment = "prod"
  vpc_id      = module.vpc.vpc_id

  ingress_rules       = ["http-80-tcp", "https-443-tcp"]
  ingress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules        = ["all-all"]
  egress_cidr_blocks  = ["0.0.0.0/0"]
}

module "elb" {
  source = "../../"

  name        = "rohanmatre-prod-elb"
  environment = "prod"

  # Internet-facing in public subnets
  internal        = false
  subnets         = module.vpc.public_subnet_ids
  security_groups = [module.sg.security_group_id]

  # Listeners — HTTP + HTTPS
  listener = [
    {
      instance_port     = 80
      instance_protocol = "HTTP"
      lb_port           = 80
      lb_protocol       = "HTTP"
    },
    {
      instance_port      = 443
      instance_protocol  = "HTTPS"
      lb_port            = 443
      lb_protocol        = "HTTPS"
      ssl_certificate_id = "arn:aws:acm:ap-south-1:123456789012:certificate/your-cert-id"
    }
  ]

  # Health check — custom path
  health_check = {
    target              = "HTTP:80/health"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
  }

  # Access logs for compliance + debugging
  access_logs = {
    bucket        = "rohanmatre-elb-access-logs-prod"
    bucket_prefix = "elb"
    interval      = 60
    enabled       = true
  }

  # Prod auto-sets: connection_draining=true, timeout=300

  tags = {
    Project = "rohanmatre-platform"
  }
}
