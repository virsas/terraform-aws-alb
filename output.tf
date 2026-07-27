output "alb_id" {
  description = "The ID of the Application Load Balancer."
  value       = try(aws_lb.vss[0].id, null)
}

output "alb_arn" {
  description = "The ARN of the Application Load Balancer."
  value       = try(aws_lb.vss[0].arn, null)
}

output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer."
  value       = try(aws_lb.vss[0].dns_name, null)
}

output "alb_zone_id" {
  description = "The canonical hosted zone ID of the Application Load Balancer."
  value       = try(aws_lb.vss[0].zone_id, null)
}

output "rule_id" {
  description = "The ID of the listener rule."
  value       = try(aws_lb_listener_rule.vss[0].id, null)
}

output "rule_arn" {
  description = "The ARN of the listener rule."
  value       = try(aws_lb_listener_rule.vss[0].arn, null)
}

output "target_id" {
  description = "The ID of the Target Group."
  value       = try(aws_lb_target_group.vss[0].id, null)
}

output "target_arn" {
  description = "The ARN of the Target Group."
  value       = try(aws_lb_target_group.vss[0].arn, null)
}

output "target_name" {
  description = "The name of the Target Group."
  value       = try(aws_lb_target_group.vss[0].name, null)
}

output "listener_http_id" {
  description = "The ID of the HTTP (port 80) listener."
  value       = try(aws_lb_listener.http[0].id, null)
}

output "listener_http_arn" {
  description = "The ARN of the HTTP (port 80) listener."
  value       = try(aws_lb_listener.http[0].arn, null)
}

output "listener_https_id" {
  description = "The ID of the HTTPS (port 443) listener."
  value       = try(aws_lb_listener.https[0].id, null)
}

output "listener_https_arn" {
  description = "The ARN of the HTTPS (port 443) listener."
  value       = try(aws_lb_listener.https[0].arn, null)
}