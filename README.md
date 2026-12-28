# AWS Application Load Balancer (ALB) Terraform Module

A highly configurable and modular Terraform module to manage AWS Application Load Balancers (ALB), Listeners (HTTP & HTTPS with automatic SSL redirection), Listener Rules, Target Groups, and Target Attachments.

---

## Features

- **Modular Architecture**: Control component creation independently using flag variables (`alb_create`, `rule_create`, `target_create`).
- **HTTP to HTTPS Redirection**: Default HTTP (port 80) listener automatically redirects all traffic to HTTPS (port 443) using `HTTP_301`.
- **Flexible Target Group Management**: Supports both `ip` and `instance` target types, gRPC, custom health check configurations, and target stickiness.
- **Advanced Listener Rules**: Supports host header, path pattern, HTTP request method, source IP, and HTTP header matching conditions with forward (weighted) or fixed-response actions.
- **Security & Performance**: Configurable SSL policy, HTTP/2, client keep-alive duration, HTTP desync mitigation modes, drop invalid headers, and access logging to S3.
- **Backward Compatible**: All variables maintain safe defaults ensuring non-breaking upgrades for existing infrastructures.

---

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.8, < 7.0 |

---

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.8, < 7.0 |

---

## Usage Examples

### Example 1: Full Application Load Balancer Deployment

Creates an internet-facing ALB with HTTP/HTTPS listeners, a Target Group for containerized/IP workloads, and a custom path-based Listener Rule.

```hcl
module "alb" {
  source = "git::https://github.com/virsas/terraform-aws-alb.git?ref=v2.0"

  # ALB Configuration
  alb_create                      = true
  alb_name                        = "my-app-alb"
  alb_internal                    = false
  alb_type                        = "application"
  alb_security_groups             = ["sg-0123456789abcdef0"]
  alb_subnets                     = ["subnet-0123456789abcdef0", "subnet-9876543210fedcba0"]
  alb_enable_deletion_protection = false
  alb_logs_enabled                = true
  alb_logs_bucket                 = "my-alb-logs-bucket"
  alb_acm                         = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012"
  alb_redirect_host               = "#{host}"

  # Target Group Configuration
  target_create     = true
  target_group_name = "my-app-tg"
  target_port       = 8080
  target_protocol   = "HTTP"
  target_vpc_id     = "vpc-0123456789abcdef0"
  target_type       = "ip"

  target_health_check = {
    path                = "/healthz"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  # Listener Rule Configuration
  rule_create                 = true
  rule_listener_arn           = module.alb.listener_https_arn
  rule_priority               = 100
  rule_action_type            = "forward"
  rule_targets                = [
    {
      arn    = module.alb.target_arn
      weight = 100
    }
  ]
  rule_condition_path_pattern = ["/api/*"]
}
```

---

### Example 2: Standalone Target Group Creation

Creates only a Target Group and attaches registered targets (e.g., EC2 instance IDs or IP addresses).

```hcl
module "target_group" {
  source = "git::https://github.com/virsas/terraform-aws-alb.git?ref=v2.0"

  target_create     = true
  target_group_name = "backend-services-tg"
  target_port       = 80
  target_protocol   = "HTTP"
  target_vpc_id     = "vpc-0123456789abcdef0"
  target_type       = "instance"
  target_targets    = ["i-0123456789abcdef0", "i-0fe987654321cbade"]

  target_health_check = {
    path     = "/api/health"
    interval = 30
    matcher  = "200-299"
  }
}
```

---

### Example 3: Listener Rule with Fixed Response

Attaches a fixed-response rule to an existing HTTPS listener to return maintenance or health responses without contacting a target.

```hcl
module "maintenance_rule" {
  source = "git::https://github.com/virsas/terraform-aws-alb.git?ref=v2.0"

  rule_create       = true
  rule_listener_arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/my-alb/1234567890123456/6543210987654321"
  rule_priority     = 10
  rule_action_type  = "fixed-response"

  rule_fixed_response = {
    content_type = "application/json"
    status_code  = "503"
    message_body = "{\"status\": \"Service Under Maintenance\"}"
  }

  rule_condition_path_pattern = ["/maintenance"]
}
```

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_alb_acm"></a> [alb\_acm](#input\_alb\_acm) | ARN of the ACM certificate for the HTTPS listener. | `string` | `""` | Yes (if `alb_create=true`) |
| <a name="input_alb_client_keep_alive"></a> [alb\_client\_keep\_alive](#input\_alb\_client\_keep\_alive) | Client keep-alive duration in seconds (60 to 604800). | `number` | `3600` | no |
| <a name="input_alb_create"></a> [alb\_create](#input\_alb\_create) | Whether to create the ALB and HTTP/HTTPS listeners. | `bool` | `false` | no |
| <a name="input_alb_desync_mitigation_mode"></a> [alb\_desync\_mitigation\_mode](#input\_alb\_desync\_mitigation\_mode) | Desync mitigation mode (`monitor`, `defensive`, `strictest`). | `string` | `"defensive"` | no |
| <a name="input_alb_drop_invalid_header_fields"></a> [alb\_drop\_invalid\_header\_fields](#input\_alb\_drop\_invalid\_header\_fields) | Indicates whether to drop invalid HTTP header fields. | `bool` | `true` | no |
| <a name="input_alb_enable_deletion_protection"></a> [alb\_enable\_deletion\_protection](#input\_alb\_enable\_deletion\_protection) | Enable deletion protection on the ALB. | `bool` | `true` | no |
| <a name="input_alb_enable_http2"></a> [alb\_enable\_http2](#input\_alb\_enable\_http2) | Enable HTTP/2 on the ALB. | `bool` | `true` | no |
| <a name="input_alb_enable_tls_version_and_cipher_suite_headers"></a> [alb\_enable\_tls\_version\_and\_cipher\_suite\_headers](#input\_alb\_enable\_tls\_version\_and\_cipher\_suite\_headers) | Enable TLS version and cipher suite request headers. | `bool` | `false` | no |
| <a name="input_alb_enable_waf_fail_open"></a> [alb\_enable\_waf\_fail\_open](#input\_alb\_enable\_waf\_fail\_open) | Enable WAF fail open mode on the ALB. | `bool` | `false` | no |
| <a name="input_alb_enable_xff_client_port"></a> [alb\_enable\_xff\_client\_port](#input\_alb\_enable\_xff\_client\_port) | Enable X-Forwarded-For client port header preservation. | `bool` | `false` | no |
| <a name="input_alb_internal"></a> [alb\_internal](#input\_alb\_internal) | Indicates whether the ALB is internal or internet-facing. | `bool` | `false` | no |
| <a name="input_alb_logs_bucket"></a> [alb\_logs\_bucket](#input\_alb\_logs\_bucket) | S3 bucket name to store ALB access logs. | `string` | `""` | Yes (if `alb_create=true`) |
| <a name="input_alb_logs_enabled"></a> [alb\_logs\_enabled](#input\_alb\_logs\_enabled) | Indicates whether access logs are enabled. | `bool` | `true` | no |
| <a name="input_alb_name"></a> [alb\_name](#input\_alb\_name) | The name of the ALB (max 32 characters). | `string` | `""` | Yes (if `alb_create=true`) |
| <a name="input_alb_preserve_host_header"></a> [alb\_preserve\_host\_header](#input\_alb\_preserve\_host\_header) | Indicates whether to preserve Host header in routed requests. | `bool` | `false` | no |
| <a name="input_alb_redirect_host"></a> [alb\_redirect\_host](#input\_alb\_redirect\_host) | Target host name for redirect action on HTTPS listener. | `string` | `""` | Yes (if `alb_create=true`) |
| <a name="input_alb_security_groups"></a> [alb\_security\_groups](#input\_alb\_security\_groups) | List of Security Group IDs to associate with the ALB. | `list(string)` | `[]` | no |
| <a name="input_alb_ssl_policy"></a> [alb\_ssl\_policy](#input\_alb\_ssl\_policy) | Security policy name for HTTPS listener. | `string` | `"ELBSecurityPolicy-FS-1-2-Res-2020-10"` | no |
| <a name="input_alb_subnets"></a> [alb\_subnets](#input\_alb\_subnets) | List of Subnet IDs to attach the ALB to. | `list(string)` | `[]` | no |
| <a name="input_alb_type"></a> [alb\_type](#input\_alb\_type) | Type of load balancer (`application` or `network`). | `string` | `"application"` | no |
| <a name="input_alb_xff_header_processing_mode"></a> [alb\_xff\_header\_processing\_mode](#input\_alb\_xff\_header\_processing\_mode) | X-Forwarded-For mode (`append`, `preserve`, `remove`). | `string` | `"append"` | no |
| <a name="input_rule_action_type"></a> [rule\_action\_type](#input\_rule\_action\_type) | Listener rule action type (`forward` or `fixed-response`). | `string` | `"forward"` | no |
| <a name="input_rule_condition_host_header"></a> [rule\_condition\_host\_header](#input\_rule\_condition\_host\_header) | Host header patterns to match for the rule. | `list(string)` | `[]` | no |
| <a name="input_rule_condition_http_header"></a> [rule\_condition\_http\_header](#input\_rule\_condition\_http\_header) | List of HTTP header condition objects (`name`, `values`). | `list(object)` | `[]` | no |
| <a name="input_rule_condition_http_request_method"></a> [rule\_condition\_http\_request\_method](#input\_rule\_condition\_http\_request\_method) | HTTP request methods to match. | `list(string)` | `[]` | no |
| <a name="input_rule_condition_path_pattern"></a> [rule\_condition\_path\_pattern](#input\_rule\_condition\_path\_pattern) | Path pattern values to match for the rule. | `list(string)` | `[]` | no |
| <a name="input_rule_condition_source_ip"></a> [rule\_condition\_source\_ip](#input\_rule\_condition\_source\_ip) | Source IP CIDR blocks to match for the rule. | `list(string)` | `[]` | no |
| <a name="input_rule_create"></a> [rule\_create](#input\_rule\_create) | Controls whether to create an ALB listener rule. | `bool` | `false` | no |
| <a name="input_rule_fixed_response"></a> [rule\_fixed\_response](#input\_rule\_fixed\_response) | Map for fixed-response action (`content_type`, `status_code`, `message_body`). | `object` | `{}` | no |
| <a name="input_rule_listener_arn"></a> [rule\_listener\_arn](#input\_rule\_listener\_arn) | ARN of the listener to attach the rule to. | `string` | `""` | Yes (if `rule_create=true`) |
| <a name="input_rule_priority"></a> [rule\_priority](#input\_rule\_priority) | Priority of the rule (1 to 50000). | `number` | `null` | no |
| <a name="input_rule_stickiness_duration"></a> [rule\_stickiness\_duration](#input\_rule\_stickiness\_duration) | Sticky session duration in seconds for rule forward action. | `number` | `300` | no |
| <a name="input_rule_stickiness_enabled"></a> [rule\_stickiness\_enabled](#input\_rule\_stickiness\_enabled) | Enables sticky sessions for forward action rules. | `bool` | `false` | no |
| <a name="input_rule_targets"></a> [rule\_targets](#input\_rule\_targets) | List of target group objects (`arn`, optional `weight`). | `list(object)` | `[]` | no |
| <a name="input_target_availability_zone"></a> [target\_availability\_zone](#input\_target\_availability\_zone) | AZ for registering targets when `target_type` is `instance`. | `string` | `null` | no |
| <a name="input_target_create"></a> [target\_create](#input\_target\_create) | Controls whether to create a Target Group. | `bool` | `false` | no |
| <a name="input_target_group_name"></a> [target\_group\_name](#input\_target\_group\_name) | Name of the target group (max 32 characters). | `string` | `""` | Yes (if `target_create=true`) |
| <a name="input_target_health_check"></a> [target\_health\_check](#input\_target\_health\_check) | Configuration map for health checks. | `any` | `null` | no |
| <a name="input_target_port"></a> [target\_port](#input\_target\_port) | Port targets listen on (1 to 65535). | `number` | `0` | Yes (if `target_create=true`) |
| <a name="input_target_protocol"></a> [target\_protocol](#input\_target\_protocol) | Target group protocol (`HTTP`, `HTTPS`, `TCP`, `TLS`, `UDP`, `TCP_UDP`, `GENEVE`). | `string` | `"HTTP"` | no |
| <a name="input_target_protocol_version"></a> [target\_protocol\_version](#input\_target\_protocol\_version) | Target protocol version (`GRPC`, `HTTP1`, `HTTP2`). | `string` | `null` | no |
| <a name="input_target_stickiness"></a> [target\_stickiness](#input\_target\_stickiness) | Configuration map for target group stickiness. | `any` | `null` | no |
| <a name="input_target_targets"></a> [target\_targets](#input\_target\_targets) | List of target IDs (IPs or Instance IDs) to attach. | `list(string)` | `[]` | no |
| <a name="input_target_type"></a> [target\_type](#input\_target\_type) | Type of target registered (`ip` or `instance`). | `string` | `"ip"` | no |
| <a name="input_target_vpc_id"></a> [target\_vpc\_id](#input\_target\_vpc\_id) | ID of the VPC for the target group. | `string` | `""` | Yes (if `target_create=true`) |

---

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_alb_arn"></a> [alb\_arn](#output\_alb\_arn) | The ARN of the Application Load Balancer. |
| <a name="output_alb_dns_name"></a> [alb\_dns\_name](#output\_alb\_dns\_name) | The DNS name of the Application Load Balancer. |
| <a name="output_alb_id"></a> [alb\_id](#output\_alb\_id) | The ID of the Application Load Balancer. |
| <a name="output_alb_zone_id"></a> [alb\_zone\_id](#output\_alb\_zone\_id) | The canonical hosted zone ID of the Application Load Balancer. |
| <a name="output_listener_http_arn"></a> [listener\_http\_arn](#output\_listener\_http\_arn) | The ARN of the HTTP (port 80) listener. |
| <a name="output_listener_http_id"></a> [listener\_http\_id](#output\_listener\_http\_id) | The ID of the HTTP (port 80) listener. |
| <a name="output_listener_https_arn"></a> [listener\_https\_arn](#output\_listener\_https\_arn) | The ARN of the HTTPS (port 443) listener. |
| <a name="output_listener_https_id"></a> [listener\_https\_id](#output\_listener\_https\_id) | The ID of the HTTPS (port 443) listener. |
| <a name="output_rule_arn"></a> [rule\_arn](#output\_rule\_arn) | The ARN of the listener rule. |
| <a name="output_rule_id"></a> [rule\_id](#output\_rule\_id) | The ID of the listener rule. |
| <a name="output_target_arn"></a> [target\_arn](#output\_target\_arn) | The ARN of the Target Group. |
| <a name="output_target_id"></a> [target\_id](#output\_target\_id) | The ID of the Target Group. |
| <a name="output_target_name"></a> [target\_name](#output\_target\_name) | The name of the Target Group. |

---

## License

MIT License. See [LICENSE](LICENSE) for details.
