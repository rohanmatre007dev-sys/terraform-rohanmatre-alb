################################################################################
# Basic Example
# Internet-facing Classic ELB with HTTP listener
#
# EXAM NOTE: For new projects prefer ALB (rohanmatre-alb-wrapper)
# Use Classic ELB (this module) for legacy workloads only
#
# What gets created:
#   - 1 Classic ELB (internet-facing)
#   - HTTP:80 listener
#   - Basic health check on HTTP:80/
#   - Connection draining (auto in prod)
#   - Cross-zone load balancing (always on)
#
# Auto-generated name: rm-dev-elb
################################################################################

provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source  = "rohanmatre007dev-sys/vpc/rohanmatre"
  version = "1.0.0"

  environment = "dev"
}

module "sg" {
  source  = "rohanmatre007dev-sys/sg/rohanmatre"
  version = "1.0.0"

  environment = "dev"
  vpc_id      = module.vpc.vpc_id

  ingress_rules       = ["http-80-tcp"]
  ingress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules        = ["all-all"]
  egress_cidr_blocks  = ["0.0.0.0/0"]
}

module "elb" {
  source = "../../"

  environment     = "dev"
  internal        = false
  subnets         = module.vpc.public_subnet_ids # public subnets for internet-facing ELB
  security_groups = [module.sg.security_group_id]

  listener = [
    {
      instance_port     = 80
      instance_protocol = "HTTP"
      lb_port           = 80
      lb_protocol       = "HTTP"
    }
  ]

  health_check = {
    target              = "HTTP:80/"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
  }
}
