resource "aws_lb" "vss" {
  count = var.alb_create ? 1 : 0

  name               = var.alb_name
  internal           = var.alb_internal
  load_balancer_type = var.alb_type
  security_groups    = var.alb_security_groups
  subnets            = var.alb_subnets

  enable_deletion_protection = var.alb_enable_deletion_protection

  enable_http2           = var.alb_enable_http2
  client_keep_alive      = var.alb_client_keep_alive
  desync_mitigation_mode = var.alb_desync_mitigation_mode

  enable_xff_client_port                      = var.alb_enable_xff_client_port
  enable_tls_version_and_cipher_suite_headers = var.alb_enable_tls_version_and_cipher_suite_headers
  enable_waf_fail_open                        = var.alb_enable_waf_fail_open
  preserve_host_header                        = var.alb_preserve_host_header
  xff_header_processing_mode                  = var.alb_xff_header_processing_mode
  drop_invalid_header_fields                  = var.alb_drop_invalid_header_fields

  access_logs {
    bucket  = var.alb_logs_bucket
    prefix  = "alb_${var.alb_name}"
    enabled = var.alb_logs_enabled
  }

}

resource "aws_lb_listener" "http" {
  count = var.alb_create ? 1 : 0

  load_balancer_arn = aws_lb.vss[0].arn

  port     = "80"
  protocol = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "https" {
  count = var.alb_create ? 1 : 0

  load_balancer_arn = aws_lb.vss[0].arn

  port     = "443"
  protocol = "HTTPS"

  ssl_policy      = var.alb_ssl_policy
  certificate_arn = var.alb_acm

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      host        = var.alb_redirect_host
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener_rule" "vss" {
  count = var.rule_create ? 1 : 0

  listener_arn = var.rule_listener_arn
  priority     = var.rule_priority

  dynamic "action" {
    for_each = var.rule_action_type == "forward" ? [1] : []
    content {
      type = "forward"

      forward {
        stickiness {
          enabled  = var.rule_stickiness_enabled
          duration = var.rule_stickiness_duration
        }

        dynamic "target_group" {
          for_each = var.rule_targets
          content {
            arn    = target_group.value.arn
            weight = lookup(target_group.value, "weight", 100)
          }
        }
      }
    }
  }

  dynamic "action" {
    for_each = var.rule_action_type == "fixed-response" ? [1] : []
    content {
      type = "fixed-response"

      fixed_response {
        content_type = lookup(var.rule_fixed_response, "content_type", "text/plain")
        status_code  = lookup(var.rule_fixed_response, "status_code", "200")
        message_body = lookup(var.rule_fixed_response, "message_body", null)
      }
    }
  }

  dynamic "condition" {
    for_each = length(var.rule_condition_host_header) > 0 ? [1] : []
    content {
      host_header {
        values = var.rule_condition_host_header
      }
    }
  }

  dynamic "condition" {
    for_each = length(var.rule_condition_path_pattern) > 0 ? [1] : []
    content {
      path_pattern {
        values = var.rule_condition_path_pattern
      }
    }
  }

  dynamic "condition" {
    for_each = length(var.rule_condition_http_request_method) > 0 ? [1] : []
    content {
      http_request_method {
        values = var.rule_condition_http_request_method
      }
    }
  }

  dynamic "condition" {
    for_each = length(var.rule_condition_source_ip) > 0 ? [1] : []
    content {
      source_ip {
        values = var.rule_condition_source_ip
      }
    }
  }

  dynamic "condition" {
    for_each = var.rule_condition_http_header
    content {
      http_header {
        http_header_name = condition.value.name
        values           = condition.value.values
      }
    }
  }
}

resource "aws_lb_target_group" "vss" {
  count = var.target_create ? 1 : 0

  name             = var.target_group_name
  target_type      = var.target_type
  port             = var.target_port
  protocol         = var.target_protocol
  protocol_version = var.target_protocol_version
  vpc_id           = var.target_vpc_id

  # Make stickiness dynamic
  dynamic "stickiness" {
    for_each = var.target_stickiness != null ? [var.target_stickiness] : []
    content {
      type            = lookup(stickiness.value, "type", "lb_cookie")
      enabled         = lookup(stickiness.value, "enabled", true)
      cookie_duration = lookup(stickiness.value, "duration", 86400)
    }
  }

  # Make health check dynamic
  dynamic "health_check" {
    for_each = var.target_health_check != null ? [var.target_health_check] : []
    content {
      port                = lookup(health_check.value, "port", var.target_port)
      protocol            = lookup(health_check.value, "protocol", var.target_protocol)
      path                = lookup(health_check.value, "path", "/")
      matcher             = lookup(health_check.value, "matcher", "200")
      interval            = lookup(health_check.value, "interval", 30)
      healthy_threshold   = lookup(health_check.value, "healthy_threshold", 2)
      unhealthy_threshold = lookup(health_check.value, "unhealthy_threshold", 2)
      timeout             = lookup(health_check.value, "timeout", 5)
    }
  }
}

resource "aws_lb_target_group_attachment" "vss" {
  count = var.target_create && length(var.target_targets) > 0 ? length(var.target_targets) : 0

  target_group_arn  = aws_lb_target_group.vss[0].arn
  target_id         = element(var.target_targets, count.index)
  availability_zone = var.target_availability_zone
}