# terraform-rohanmatre-elb

Terraform wrapper module for AWS Classic Load Balancer (ELB) — built on top of [terraform-aws-modules/elb/aws](https://registry.terraform.io/modules/terraform-aws-modules/elb/aws).

> **EXAM NOTE:** Classic ELB is the older generation load balancer.
> For **new workloads** use `rohanmatre-alb-wrapper` (ALB — Application Load Balancer).
> Use this module only for **legacy workloads** that require Classic ELB.

This wrapper adds:
- **Auto naming** → `rm-{environment}-elb` (short — ELB has 32 char limit)
- **Auto tagging** → `Environment`, `Owner`, `GitHubRepo`, `ManagedBy`
- **Env-aware draining** → connection draining auto-enabled in prod
- **Cross-zone LB** → always enabled for even distribution
- **Safe defaults** → HTTP:80 listener, basic health check

---

## ELB vs ALB vs NLB (EXAM)

| | Classic ELB | ALB | NLB |
|---|---|---|---|
| Layer | 4 + 7 | 7 (HTTP/HTTPS) | 4 (TCP/UDP) |
| Path routing | No | Yes | No |
| Target groups | No | Yes | Yes |
| Static IP | No | No | Yes |
| WebSockets | No | Yes | Yes |
| Use case | Legacy | Web apps, microservices | High-performance, gaming |

---

## Dependencies

```hcl
subnets         = module.vpc.public_subnet_ids   # rohanmatre-vpc-wrapper
security_groups = [module.sg.security_group_id]  # rohanmatre-sg-wrapper
```

---

## Usage

### Basic (dev)

```hcl
module "elb" {
  source  = "rohanmatre007dev-sys/elb/rohanmatre"
  version = "1.0.0"

  environment     = "dev"
  subnets         = module.vpc.public_subnet_ids
  security_groups = [module.sg.security_group_id]

  listener = [{
    instance_port     = 80
    instance_protocol = "HTTP"
    lb_port           = 80
    lb_protocol       = "HTTP"
  }]

  health_check = {
    target              = "HTTP:80/"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
  }
}
```

### Advanced (prod with HTTPS + access logs)

```hcl
module "elb" {
  source  = "rohanmatre007dev-sys/elb/rohanmatre"
  version = "1.0.0"

  environment     = "prod"
  subnets         = module.vpc.public_subnet_ids
  security_groups = [module.sg.security_group_id]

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

  health_check = {
    target              = "HTTP:80/health"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
  }

  access_logs = {
    bucket  = "my-elb-logs-bucket"
    enabled = true
  }
}
```

---

## Environment-Aware Behavior

| Setting | dev / stage | prod |
|---|---|---|
| Connection draining | Off by default | Auto-enabled |
| Connection draining timeout | User-defined | Auto: 300 seconds |
| Cross-zone load balancing | Always on | Always on |

---

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `create_elb` | Controls whether resources will be created | `bool` | `true` |
| `region` | AWS region | `string` | `"ap-south-1"` |
| `environment` | Environment: dev, stage, prod | `string` | `"dev"` |
| `name` | ELB name. Auto-generated if null (max 32 chars) | `string` | `null` |
| `internal` | Create internal ELB | `bool` | `false` |
| `subnets` | Subnet IDs from rohanmatre-vpc-wrapper | `list(string)` | `null` |
| `security_groups` | SG IDs from rohanmatre-sg-wrapper | `list(string)` | `null` |
| `listener` | List of listener blocks | `list(map(string))` | HTTP:80 |
| `health_check` | Health check configuration | `map(string)` | HTTP:80/ |
| `connection_draining` | Enable connection draining | `bool` | `false` |
| `connection_draining_timeout` | Draining timeout in seconds | `number` | `300` |
| `instances` | EC2 instance IDs to register | `list(string)` | `[]` |
| `access_logs` | S3 access logs configuration | `map(string)` | `{}` |
| `tags` | Additional tags | `map(string)` | `{}` |

---

## Outputs

| Name | Description | Consumed By |
|---|---|---|
| `elb_dns_name` | DNS name of the ELB | Route53 alias records |
| `elb_zone_id` | Hosted zone ID for Route53 | Route53 alias records |
| `elb_name` | Name of the ELB | Reference |
| `elb_arn` | ARN of the ELB | IAM policies |
| `elb_instances` | Registered instance IDs | Reference |
| `elb_source_security_group_id` | SG ID for backend instance ingress rules | SG rules |

---

## Notes

- Auto-generates name as `rm-{environment}-elb` (short due to 32 char ELB limit)
- Merges tags with `{Environment, Owner=rohanmatre, GitHubRepo, ManagedBy=terraform}`
- For HTTPS listeners, provide ACM certificate ARN in `ssl_certificate_id`
- Upstream module: [terraform-aws-modules/elb/aws >= 4.0](https://registry.terraform.io/modules/terraform-aws-modules/elb/aws)
- Default region: `ap-south-1`

---

## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.5.7 |
| aws | >= 4.0 |
