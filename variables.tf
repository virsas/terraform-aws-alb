# --- ALB Variables ---

variable "alb_create" {
  description = "Whether to create the Application Load Balancer (ALB). Defaults to false."
  type = bool
  default = false
}

variable "alb_name" {
  description = "The name of the ALB. This should be a unique identifier for your load balancer."
  type = string
  default = ""
  validation {
    condition = var.alb_create == false || (var.alb_create == true && length(var.alb_name) > 0)
    error_message = "The 'alb_name' variable is required when 'alb_create' is set to true."
  }
}

variable "alb_internal" {
  description = "Indicates whether the ALB is internal (private) or internet-facing. Defaults to false (internet-facing)."
  type = bool
  default = false
}

variable "alb_type" {
  description = "The type of load balancer. Valid values are 'application' or 'network'. Defaults to 'application'."
  type = string
  default = "application"
  validation {
    condition     = contains(["application", "network"], var.alb_type)
    error_message = "Invalid value for 'alb_type'. Must be one of: 'application', 'network'."
  }
}

variable "alb_security_groups" {
  description = "A list of security group IDs to associate with the ALB."
  type = list(string)
  default = []
}

variable "alb_subnets" {
  description = "A list of subnet IDs to attach the ALB to."
  type = list(string)
  default = []
}

variable "alb_enable_deletion_protection" {
  description = "Indicates whether deletion protection is enabled for the ALB. Defaults to true."
  type = bool
  default = true
}

variable "alb_enable_http2" {
  description = "Indicates whether HTTP/2 is enabled for the ALB. Defaults to true."
  type = bool
  default = true
}

variable "alb_client_keep_alive" {
  description = " Client keep alive value in seconds. The valid range is 60-604800 seconds. The default is 3600 seconds."
  type = number
  default = 3600
}

variable "alb_desync_mitigation_mode" {
  description = "The desync mitigation mode for the ALB. Valid values are 'monitor', 'defensive' or 'strictest'. Defaults to 'defensive'."
  type = string
  default = "defensive"
  validation {
    condition     = contains(["monitor", "defensive", "strictest"], var.alb_desync_mitigation_mode)
    error_message = "Invalid value for 'alb_desync_mitigation_mode'. Must be one of: 'monitor', 'defensive', 'strictest'."
  }
}

variable "alb_enable_xff_client_port" {
  description = "Indicates whether to enable the X-Forwarded-For client port preservation. Defaults to false."
  type = bool
  default = false
}

variable "alb_enable_tls_version_and_cipher_suite_headers" {
  description = "Indicates whether to enable the TLS version and cipher suite headers. Defaults to false."
  type = bool
  default = false
}

variable "alb_enable_waf_fail_open" {
  description = "Indicates whether to enable WAF fail open. Defaults to false."
  type = bool
  default = false
}

variable "alb_preserve_host_header" {
  description = "Indicates whether to preserve the host header. Defaults to false."
  type = bool
  default = false
}

variable "alb_xff_header_processing_mode" {
  description = "The X-Forwarded-For header processing mode. Valid values are 'append', 'preserve', and 'remove'. Defaults to 'append'."
  type = string
  default = "append"
  validation {
    condition     = contains(["append", "preserve", "remove"], var.alb_xff_header_processing_mode)
    error_message = "Invalid value for 'alb_xff_header_processing_mode'. Must be one of: 'append', 'preserve', 'remove'."
  }
}

variable "alb_drop_invalid_header_fields" {
  description = "Indicates whether to drop invalid header fields. Defaults to true."
  type = bool
  default = true
}

variable "alb_logs_bucket" {
  description = "The name of the S3 bucket to store ALB access logs."
  type = string
  default = ""
  validation {
    condition = var.alb_create == false || (var.alb_create == true && length(var.alb_logs_bucket) > 0)
    error_message = "The 'alb_logs_bucket' variable is required when 'alb_create' is set to true."
  }
}

variable "alb_logs_enabled" {
  description = "Indicates whether access logs are enabled for the ALB. Defaults to true."
  type = bool
  default = true
}

variable "alb_ssl_policy" {
  description = "The name of the SSL policy to use for HTTPS listener. Defaults to 'ELBSecurityPolicy-FS-1-2-Res-2020-10'."
  type = string
  default = "ELBSecurityPolicy-FS-1-2-Res-2020-10"
}

variable "alb_acm" {
  description = "The ARN of the ACM certificate to use for HTTPS listener."
  type = string
  default = ""
  validation {
    condition = var.alb_create == false || (var.alb_create == true && length(var.alb_acm) > 0)
    error_message = "The 'alb_acm' variable is required when 'alb_create' is set to true."
  }
}

variable "alb_redirect_host" {
  description = "The Host to redirect HTTP traffic to."
  type = string
  default = ""
  validation {
    condition = var.alb_create == false || (var.alb_create == true && length(var.alb_redirect_host) > 0)
    error_message = "The 'alb_redirect_host' variable is required when 'alb_create' is set to true."
  }
}

# --- ALB Rules ---

variable "rule_create" {
  description = "Whether to create the Application Load Balancer rule. Defaults to false."
  type = bool
  default = false
}

variable "rule_listener_arn" {
  description = "The ARN of the listener to attach the rule to."
  type = string
  default = ""
  validation {
    condition = var.rule_create == false || (var.rule_create == true && length(var.rule_listener_arn) > 0)
    error_message = "The 'rule_listener_arn' variable is required when 'rule_create' is set to true."
  }
}

variable "rule_priority" {
  description = "The priority of the rule. Rules are evaluated in order of priority, from lowest to highest."
  type = number
  default = null
  validation {
    condition = var.rule_priority == null ? true : (var.rule_priority > 0 && var.rule_priority <= 50000)
    error_message = "The 'rule_priority' variable must be between 1 and 50000."
  }
}

variable "rule_action_type" {
  description = "The type of action for the listener rule. Can be 'forward' or 'fixed-response'."
  type        = string
  default     = "forward"
  validation {
    condition     = contains(["forward", "fixed-response"], var.rule_action_type)
    error_message = "The 'rule_action_type' must be 'forward' or 'fixed-response'."
  }
}

variable "rule_targets" {
  description = "A list of target groups to forward to. Each target group should be a map with 'arn' and optionally 'weight'."
  type = list(object({
    arn    = string
    weight = optional(number, 100)
  }))
  default = []
}

variable "rule_fixed_response" {
  description = "Configuration for a 'fixed-response' action, used when 'rule_action_type' is 'fixed-response'."
  type = object({
    content_type = optional(string, "text/plain")
    status_code  = optional(string, "200")
    message_body = optional(string, null)
  })
  default = {}
  validation {
    condition     = var.rule_action_type != "fixed-response" || (var.rule_fixed_response.status_code >= "200" && var.rule_fixed_response.status_code <= "599")
    error_message = "Fixed response status code must be between 200 and 599."
  }
}

variable "rule_condition_host_header" {
  description = "A host header value to match for the rule."
  type = list(string)
  default = []
}

variable "rule_condition_path_pattern" {
  description = "A list of path pattern values to match for the rule."
  type = list(string)
  default = []
}

variable "rule_condition_http_request_method" {
  description = "A list of HTTP request methods to match for the rule."
  type = list(string)
  default = []
}

variable "rule_condition_source_ip" {
  description = "A list of source IP addresses or CIDR ranges to match for the rule."
  type = list(string)
  default = []
}

variable "rule_condition_http_header" {
  description = "A list of objects for HTTP header conditions. Each object must have 'name' (string) and 'values' (list of strings)."
  type = list(object({
    name    = string
    values = list(string)
  }))
  default = []
}

variable "rule_stickiness_enabled" {
  description = "Indicates whether sticky sessions are enabled for the forward action. Defaults to false."
  type = bool
  default = false
}

variable "rule_stickiness_duration" {
  description = "The duration (in seconds) for sticky sessions. Defaults to 300 seconds."
  type = number
  default = 300
}

## -- ALB Targets --
variable "target_create" {
  description = "Whether to create the target group. Defaults to false."
  type = bool
  default = false
}

variable "target_group_name" {
  description = "The name of the target group."
  type = string
  default = ""
  validation {
    condition = var.target_create == false || (var.target_create == true && length(var.target_group_name) > 0)
    error_message = "The 'target_group_name' variable is required when 'target_create' is set to true."
  }
}

variable "target_port" {
  description = "The port on which the targets are listening."
  type = number
  default = 0
  validation {
    condition = var.target_create == false || (var.target_create == true && var.target_port != 0)
    error_message = "The 'target_port' variable is required when 'target_create' is set to true."
  }
}

variable "target_protocol" {
  description = "The protocol to use to connect with the target."
  type = string
  default = "HTTP"
}

variable "target_protocol_version" {
  description = "The protocol version. The possible values are 'GRPC'. Note that the 'GRPC' protocol version is not supported with the 'instance' target type."
  type = string
  default = null
}

variable "target_vpc_id" {
  description = "The ID of the VPC for the targets."
  type = string
  default = ""
  validation {
    condition = var.target_create == false || (var.target_create == true && length(var.target_vpc_id) > 0)
    error_message = "The 'target_vpc_id' variable is required when 'target_create' is set to true."
  }
}

variable "target_type" {
  description = "The type of target that you must specify when registering targets with this target group. The possible values are 'instance' (targets are specified by instance ID) or 'ip' (targets are specified by IP address). The default is 'ip'."
  type = string
  default = "ip"
  validation {
    condition     = contains(["instance", "ip"], var.target_type)
    error_message = "Invalid value for 'target_type'. Must be one of: 'instance', 'ip'."
  }
}

variable "target_stickiness" {
  description = <<EOD
A map to define sticky sessions configuration. This allows you to route requests from the same client to the same target within the target group.

Example:

target_stickiness = {
  type     = "lb_cookie"  // The only current possible values are lb_cookie, app_cookie for ALBs or source_ip for NLBs
  enabled  = true         // Enable sticky sessions
  duration = 86400        // Sticky session duration in seconds (1 day). Only used when the type is lb_cookie.
}

The map can contain the following attributes:

- type: The type of sticky sessions. The only current possible values are lb_cookie, app_cookie for ALBs and source_ip for NLBs.
- enabled: Indicates whether sticky sessions are enabled. Defaults to true.
- duration: The time period, in seconds, during which requests from a client should be routed to the same target. After this time period expires, the load balancer-generated cookie is considered stale. The range is 1 second to 7 days (604800 seconds). The default value is 1 day (86400 seconds).
EOD
  type = any
  default = null
}

variable "target_health_check" {
  description = <<EOD
A map to define health check configuration. This allows you to configure how the load balancer checks the health of the targets in the target group.

Example:

target_health_check = {
  port                = 8080      // Port to check
  protocol            = "HTTP"     // Protocol to use for health checks
  path                = "/status"  // Path to check
  matcher             = "200"      // Matcher for healthy response
  interval            = 10         // Health check interval in seconds
  healthy_threshold   = 3          // Consecutive successes to consider healthy
  unhealthy_threshold = 2          // Consecutive failures to consider unhealthy
  timeout             = 5          // Timeout for health checks in seconds
}

The map can contain the following attributes:

- port: The port the load balancer uses when performing health checks on targets. The default is 'traffic-port', which indicates the port on which each target receives traffic from the load balancer.
- protocol: The protocol the load balancer uses when performing health checks on targets. The possible values are 'HTTP', 'HTTPS', 'TCP', 'TLS', 'UDP', and 'TCP_UDP'. The default is TCP. If you specify the 'UDP' protocol, the default is UDP.
- path: The ping path that is the destination on the targets for health checks. The default is /. The health check is considered successful if the destination responds with a 200 OK HTTP status code.
- matcher: The HTTP code to use when checking for a successful response from a target. You can specify a single HTTP code (e.g., "200") or a range of codes (e.g., "200-299").
- interval: The approximate amount of time, in seconds, between health checks of an individual target. The default is 30 seconds.
- healthy_threshold: The number of consecutive health check successes required before considering an unhealthy target healthy. The default is 2.
- unhealthy_threshold: The number of consecutive health check failures required before considering a target unhealthy. The default is 2.
- timeout: The amount of time, in seconds, during which no response from a target means a failed health check. The range is 2 to 120 seconds. The default is 5 seconds.
EOD
  type = any
  default = null
}

variable "target_targets" {
  description = "A list of register targets for the target group. This is the targets that will be attached to the target group."
  type = list(string)
  default = []
}

variable "target_availability_zone" {
  description = "The availability zone to register the targets in. This is only used when the target type is 'instance'."
  type = string
  default = null
}