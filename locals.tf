locals {
  ##############################################################################
  # Naming
  # Pattern: rohanmatre-{environment}-{region}-elb
  # Example: rohanmatre-dev-ap-south-1-elb
  # NOTE: ELB name has a 32 character limit — keep it short
  ##############################################################################
  local_name = "rm-${var.environment}-elb"
  name       = var.name == null ? local.local_name : var.name

  ##############################################################################
  # Environment-Aware Logic
  # EXAM: Prod ELB should have:
  #   - Connection draining enabled (no dropped requests during deployments)
  #   - Access logs enabled (audit trail)
  #   - Cross-zone load balancing always on (even distribution)
  ##############################################################################
  is_prod = var.environment == "prod"

  # Connection draining — always on in prod
  connection_draining = local.is_prod ? true : var.connection_draining

  # Connection draining timeout — more time in prod for long-running requests
  connection_draining_timeout = local.is_prod ? 300 : var.connection_draining_timeout

  # Cross-zone load balancing — always on
  cross_zone_load_balancing = true

  ##############################################################################
  # Common Tags
  ##############################################################################
  common_tags = {
    Environment = var.environment
    Owner       = "rohanmatre"
    GitHubRepo  = "terraform-rohanmatre-elb"
    ManagedBy   = "terraform"
  }

  tags = merge(local.common_tags, var.tags, { Name = local.name })
}
