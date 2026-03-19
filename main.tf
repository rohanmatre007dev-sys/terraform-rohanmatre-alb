################################################################################
# Wrapper calls the official upstream module
# Source: terraform-aws-modules/elb/aws
# Docs:   https://registry.terraform.io/modules/terraform-aws-modules/elb/aws
#
# This wrapper adds:
#   - Auto naming:               rm-{env}-elb (short — ELB has 32 char limit)
#   - Auto tagging:              Environment, Owner, GitHubRepo, ManagedBy
#   - Env-aware draining:        connection draining auto-enabled in prod
#   - Cross-zone LB:             always enabled for even distribution
#   - Safe defaults:             HTTP:80 listener, basic health check
#
# EXAM NOTE:
#   Classic ELB = older generation, use for legacy workloads
#   For NEW workloads → use ALB (HTTP/HTTPS) or NLB (TCP/UDP)
#   ELB does NOT support target groups or path-based routing
################################################################################

module "elb" {
  source  = "terraform-aws-modules/elb/aws"
  version = ">= 4.0"

  ##############################################################################
  # General
  ##############################################################################
  create_elb  = var.create_elb
  name        = local.name
  name_prefix = var.name_prefix
  tags        = local.tags

  ##############################################################################
  # ELB Core
  # EXAM: internal=false = internet-facing (in public subnets)
  # EXAM: internal=true  = internal only (in private subnets)
  # EXAM: cross_zone_load_balancing = distribute traffic evenly across all AZs
  ##############################################################################
  cross_zone_load_balancing = local.cross_zone_load_balancing
  idle_timeout              = var.idle_timeout
  internal                  = var.internal
  security_groups           = var.security_groups
  subnets                   = var.subnets

  ##############################################################################
  # Listener
  # EXAM: ELB listener = port/protocol on which ELB accepts traffic
  # EXAM: HTTPS requires ssl_certificate_id (ACM certificate ARN)
  # EXAM: ELB does NOT support path-based routing (use ALB for that)
  # EXAM: Ports: lb_port = client → ELB, instance_port = ELB → backend
  ##############################################################################
  listener = var.listener

  ##############################################################################
  # Health Check
  # EXAM: Target format = PROTOCOL:PORT/PATH (e.g. HTTP:80/health)
  # EXAM: interval = seconds between checks
  # EXAM: timeout = seconds before check fails (must be < interval)
  # EXAM: healthy_threshold = consecutive successes to mark healthy
  # EXAM: unhealthy_threshold = consecutive failures to mark unhealthy
  ##############################################################################
  health_check = var.health_check

  ##############################################################################
  # Connection Draining
  # Auto-enabled in prod via locals
  # EXAM: Without draining → ELB immediately stops routing to deregistered instance
  # EXAM: With draining → ELB waits for in-flight requests to complete (graceful)
  # EXAM: connection_draining_timeout = max seconds to wait (default 300)
  ##############################################################################
  connection_draining         = local.connection_draining
  connection_draining_timeout = local.connection_draining_timeout

  ##############################################################################
  # Instances
  # EXAM: Classic ELB attaches directly to EC2 instances
  # EXAM: ALB uses target groups instead — more flexible
  ##############################################################################
  instances           = var.instances
  number_of_instances = var.number_of_instances

  ##############################################################################
  # Access Logs
  # EXAM: Access logs = stored in S3, useful for compliance and debugging
  # EXAM: Logs every request received by ELB
  ##############################################################################
  access_logs = var.access_logs
}
