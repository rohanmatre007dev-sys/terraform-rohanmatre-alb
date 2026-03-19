################################################################################
# ELB Outputs
################################################################################

output "elb_id" {
  description = "Name/ID of the ELB"
  value       = module.elb.elb_id
}

output "elb_name" {
  description = "Name of the ELB"
  value       = module.elb.elb_name
}

output "elb_arn" {
  description = "ARN of the ELB"
  value       = module.elb.elb_arn
}

output "elb_dns_name" {
  description = "DNS name of the ELB — use this in Route53 alias records"
  value       = module.elb.elb_dns_name
}

output "elb_zone_id" {
  description = "Canonical hosted zone ID — used in Route53 alias records"
  value       = module.elb.elb_zone_id
}

output "elb_instances" {
  description = "List of EC2 instance IDs registered with the ELB"
  value       = module.elb.elb_instances
}

output "elb_source_security_group_id" {
  description = "SG ID for inbound rules on backend instances from ELB"
  value       = module.elb.elb_source_security_group_id
}
