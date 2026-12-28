# --- ALB Variables ---

variable "alb_create" {
  description = "Whether to create the Application Load Balancer (ALB) and default HTTP/HTTPS listeners."
  type        = bool
  default     = false
}

variable "alb_name" {
  description = "The name of the ALB. Must be unique within the region and contain up to 32 alphanumeric characters or hyphens."
  type        = string
  default     = ""
  validation {
    condition     = var.alb_create == false || (var.alb_create == true && try(length(var.alb_name), 0) > 0 && try(length(var.alb_name), 0) <= 32)
    error_message = "The 'alb_name' variable is required when 'alb_create' is set to true and must not exceed 32 characters."
  }
}

variable "alb_internal" {
  description = "Indicates whether the ALB is internal (private) or internet-facing. Set to 'true' for private load balancers."
  type        = bool
  default     = false
}

variable "alb_type" {
  description = "The type of load balancer to create. Valid values are 'application' or 'network'."
  type        = string
  default     = "application"
  validation {
    condition     = try(contains(["application", "network"], var.alb_type), false)
    error_message = "Invalid value for 'alb_type'. Must be one of: 'application', 'network'."
  }
}

variable "alb_security_groups" {
  description = "A list of Security Group IDs to associate with the ALB."
  type        = list(string)
  default     = []
}

variable "alb_subnets" {
  description = "A list of Subnet IDs to attach the ALB to. For Application Load Balancers, at least two subnets in different Availability Zones must be specified."
  type        = list(string)
  default     = []
}

variable "alb_enable_deletion_protection" {
  description = "If true, deletion protection will be enabled on the ALB to prevent accidental deletion."
  type        = bool
  default     = true
}

variable "alb_enable_http2" {
  description = "Indicates whether HTTP/2 is enabled on the ALB."
  type        = bool
  default     = true
}

variable "alb_client_keep_alive" {
  description = "Client keep-alive value in seconds. Valid range is 60 to 604800 seconds (1 minute to 7 days)."
  type        = number
  default     = 3600
  validation {
    condition     = try(var.alb_client_keep_alive >= 60 && var.alb_client_keep_alive <= 604800, false)
    error_message = "The 'alb_client_keep_alive' variable must be between 60 and 604800 seconds."
  }
}

variable "alb_desync_mitigation_mode" {
  description = "Determines how the load balancer handles requests that might pose a security risk due to HTTP desync. Valid values are 'monitor', 'defensive', or 'strictest'."
  type        = string
  default     = "defensive"
  validation {
    condition     = try(contains(["monitor", "defensive", "strictest"], var.alb_desync_mitigation_mode), false)
    error_message = "Invalid value for 'alb_desync_mitigation_mode'. Must be one of: 'monitor', 'defensive', 'strictest'."
  }
}

variable "alb_enable_xff_client_port" {
  description = "Indicates whether to enable X-Forwarded-For client port header preservation."
  type        = bool
  default     = false
}

variable "alb_enable_tls_version_and_cipher_suite_headers" {
  description = "Indicates whether to enable TLS version and cipher suite request headers."
  type        = bool
  default     = false
}

variable "alb_enable_waf_fail_open" {
  description = "Indicates whether to enable WAF fail open mode on the ALB."
  type        = bool
  default     = false
}

variable "alb_preserve_host_header" {
  description = "Indicates whether to preserve the Host header in requests routed to targets."
  type        = bool
  default     = false
}

variable "alb_xff_header_processing_mode" {
  description = "The X-Forwarded-For header processing mode. Valid values are 'append', 'preserve', and 'remove'."
  type        = string
  default     = "append"
  validation {
    condition     = try(contains(["append", "preserve", "remove"], var.alb_xff_header_processing_mode), false)
    error_message = "Invalid value for 'alb_xff_header_processing_mode'. Must be one of: 'append', 'preserve', 'remove'."
  }
}

variable "alb_drop_invalid_header_fields" {
  description = "Indicates whether HTTP headers with invalid header fields are dropped by the load balancer."
  type        = bool
  default     = true
}

variable "alb_logs_bucket" {
  description = "The name of the S3 bucket to store ALB access logs. Required when 'alb_create' is set to true."
  type        = string
  default     = ""
  validation {
    condition     = var.alb_create == false || (var.alb_create == true && try(length(var.alb_logs_bucket), 0) > 0)
    error_message = "The 'alb_logs_bucket' variable is required when 'alb_create' is set to true."
  }
}

variable "alb_logs_enabled" {
  description = "Indicates whether access logs are enabled for the ALB."
  type        = bool
  default     = true
}

variable "alb_ssl_policy" {
  description = "The name of the SSL policy to use for the HTTPS listener."
  type        = string
  default     = "ELBSecurityPolicy-FS-1-2-Res-2020-10"
}

variable "alb_acm" {
  description = "The ARN of the AWS Certificate Manager (ACM) certificate for the HTTPS listener. Required when 'alb_create' is set to true."
  type        = string
  default     = ""
  validation {
    condition     = var.alb_create == false || (var.alb_create == true && try(length(var.alb_acm), 0) > 0)
    error_message = "The 'alb_acm' variable is required when 'alb_create' is set to true."
  }
}

variable "alb_redirect_host" {
  description = "The Host name to redirect HTTP/HTTPS traffic to in default action on HTTPS listener."
  type        = string
  default     = ""
  validation {
    condition     = var.alb_create == false || (var.alb_create == true && try(length(var.alb_redirect_host), 0) > 0)
    error_message = "The 'alb_redirect_host' variable is required when 'alb_create' is set to true."
  }
}

# --- ALB Rules ---

variable "rule_create" {
  description = "Whether to create an Application Load Balancer listener rule."
  type        = bool
  default     = false
}

variable "rule_listener_arn" {
  description = "The ARN of the ALB listener to attach the rule to. Required when 'rule_create' is set to true."
  type        = string
  default     = ""
  validation {
    condition     = var.rule_create == false || (var.rule_create == true && try(length(var.rule_listener_arn), 0) > 0)
    error_message = "The 'rule_listener_arn' variable is required when 'rule_create' is set to true."
  }
}

variable "rule_priority" {
  description = "The priority for the listener rule between 1 and 50000. Rules are evaluated in order of priority, from lowest to highest."
  type        = number
  default     = null
  validation {
    condition     = var.rule_priority == null ? true : try(var.rule_priority >= 1 && var.rule_priority <= 50000, false)
    error_message = "The 'rule_priority' variable must be between 1 and 50000."
  }
}

variable "rule_action_type" {
  description = "The type of action for the listener rule. Valid values are 'forward' or 'fixed-response'."
  type        = string
  default     = "forward"
  validation {
    condition     = try(contains(["forward", "fixed-response"], var.rule_action_type), false)
    error_message = "The 'rule_action_type' variable must be 'forward' or 'fixed-response'."
  }
}

variable "rule_targets" {
  description = "A list of target groups to forward traffic to when 'rule_action_type' is 'forward'. Each object specifies 'arn' and optional 'weight' (default 100)."
  type = list(object({
    arn    = string
    weight = optional(number, 100)
  }))
  default = []
}

variable "rule_fixed_response" {
  description = "Configuration for a 'fixed-response' action when 'rule_action_type' is 'fixed-response'."
  type = object({
    content_type = optional(string, "text/plain")
    status_code  = optional(string, "200")
    message_body = optional(string, null)
  })
  default = {}
  validation {
    condition     = var.rule_action_type != "fixed-response" || try(var.rule_fixed_response.status_code >= "200" && var.rule_fixed_response.status_code <= "599", false)
    error_message = "Fixed response status code must be between 200 and 599."
  }
}

variable "rule_condition_host_header" {
  description = "A list of host header patterns to match for the rule (e.g. ['app.example.com', '*.example.com'])."
  type        = list(string)
  default     = []
}

variable "rule_condition_path_pattern" {
  description = "A list of path patterns to match for the rule (e.g. ['/api/*', '/images/*'])."
  type        = list(string)
  default     = []
}

variable "rule_condition_http_request_method" {
  description = "A list of HTTP request methods to match for the rule (e.g. ['GET', 'POST'])."
  type        = list(string)
  default     = []
}

variable "rule_condition_source_ip" {
  description = "A list of source IP addresses or CIDR blocks to match for the rule (e.g. ['10.0.0.0/16'])."
  type        = list(string)
  default     = []
}

variable "rule_condition_http_header" {
  description = "A list of HTTP header condition objects to match for the rule. Each object must contain 'name' (string) and 'values' (list of strings)."
  type = list(object({
    name   = string
    values = list(string)
  }))
  default = []
}

variable "rule_stickiness_enabled" {
  description = "Indicates whether target group stickiness is enabled for the forward action rule."
  type        = bool
  default     = false
}

variable "rule_stickiness_duration" {
  description = "The duration (in seconds) for target group stickiness. Valid range is 1 to 604800 seconds."
  type        = number
  default     = 300
  validation {
    condition     = try(var.rule_stickiness_duration >= 1 && var.rule_stickiness_duration <= 604800, false)
    error_message = "The 'rule_stickiness_duration' variable must be between 1 and 604800 seconds."
  }
}

# --- ALB Targets ---

variable "target_create" {
  description = "Whether to create a Target Group."
  type        = bool
  default     = false
}

variable "target_group_name" {
  description = "The name of the target group. Must be 32 characters or fewer. Required when 'target_create' is set to true."
  type        = string
  default     = ""
  validation {
    condition     = var.target_create == false || (var.target_create == true && try(length(var.target_group_name), 0) > 0 && try(length(var.target_group_name), 0) <= 32)
    error_message = "The 'target_group_name' variable is required when 'target_create' is set to true and must not exceed 32 characters."
  }
}

variable "target_port" {
  description = "The port on which targets receive traffic (1 to 65535). Required when 'target_create' is set to true."
  type        = number
  default     = 0
  validation {
    condition     = var.target_create == false || (var.target_create == true && try(var.target_port >= 1 && var.target_port <= 65535, false))
    error_message = "The 'target_port' variable must be between 1 and 65535 when 'target_create' is set to true."
  }
}

variable "target_protocol" {
  description = "The protocol to use for routing traffic to targets. Valid values are 'HTTP', 'HTTPS', 'TCP', 'TLS', 'UDP', 'TCP_UDP', or 'GENEVE'."
  type        = string
  default     = "HTTP"
  validation {
    condition     = try(contains(["HTTP", "HTTPS", "TCP", "TLS", "UDP", "TCP_UDP", "GENEVE"], upper(var.target_protocol)), false)
    error_message = "Invalid value for 'target_protocol'. Must be one of: 'HTTP', 'HTTPS', 'TCP', 'TLS', 'UDP', 'TCP_UDP', 'GENEVE'."
  }
}

variable "target_protocol_version" {
  description = "The protocol version for the target group. Valid values are 'GRPC', 'HTTP1', 'HTTP2'. Note: 'GRPC' is not supported with 'instance' target type."
  type        = string
  default     = null
  validation {
    condition     = var.target_protocol_version == null || try(contains(["GRPC", "HTTP1", "HTTP2"], var.target_protocol_version), false)
    error_message = "Invalid value for 'target_protocol_version'. Must be one of: 'GRPC', 'HTTP1', 'HTTP2'."
  }
}

variable "target_vpc_id" {
  description = "The ID of the VPC in which to create the target group. Required when 'target_create' is set to true."
  type        = string
  default     = ""
  validation {
    condition     = var.target_create == false || (var.target_create == true && try(length(var.target_vpc_id), 0) > 0)
    error_message = "The 'target_vpc_id' variable is required when 'target_create' is set to true."
  }
}

variable "target_type" {
  description = "The type of target registered with this target group. Valid values are 'instance' or 'ip'."
  type        = string
  default     = "ip"
  validation {
    condition     = try(contains(["instance", "ip"], var.target_type), false)
    error_message = "Invalid value for 'target_type'. Must be one of: 'instance', 'ip'."
  }
}

variable "target_stickiness" {
  description = <<EOD
A map to define sticky session configuration for the target group.

Example:
```hcl
target_stickiness = {
  type     = "lb_cookie"  # Possible values: "lb_cookie", "app_cookie" (ALB) or "source_ip" (NLB)
  enabled  = true
  duration = 86400        # Cookie duration in seconds (1 to 604800)
}
```

Attributes:
- `type` (string): The type of sticky sessions.
- `enabled` (bool): Whether sticky sessions are enabled (default: true).
- `duration` (number): Duration in seconds during which requests are routed to the same target (default: 86400).
EOD
  type        = any
  default     = null
}

variable "target_health_check" {
  description = <<EOD
A map to define health check configuration for the target group.

Example:
```hcl
target_health_check = {
  port                = 8080      # Port to check (default: traffic-port)
  protocol            = "HTTP"     # Protocol to use for health checks
  path                = "/status"  # Path to check (default: "/")
  matcher             = "200"      # Matcher HTTP status code or range (e.g. "200" or "200-299")
  interval            = 10         # Health check interval in seconds (default: 30)
  healthy_threshold   = 3          # Consecutive successes required (default: 2)
  unhealthy_threshold = 2          # Consecutive failures required (default: 2)
  timeout             = 5          # Response timeout in seconds (default: 5)
}
```

Attributes:
- `port` (string/number): Health check port.
- `protocol` (string): Health check protocol.
- `path` (string): HTTP path for health checks.
- `matcher` (string): Success status codes.
- `interval` (number): Seconds between checks.
- `healthy_threshold` (number): Success count threshold.
- `unhealthy_threshold` (number): Failure count threshold.
- `timeout` (number): Response timeout seconds.
EOD
  type        = any
  default     = null
}

variable "target_targets" {
  description = "A list of target IDs (IP addresses or EC2 Instance IDs depending on 'target_type') to attach to the target group."
  type        = list(string)
  default     = []
}

variable "target_availability_zone" {
  description = "The Availability Zone to register targets in. Only applicable when 'target_type' is 'instance'."
  type        = string
  default     = null
}