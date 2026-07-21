output "alb_id" {
  value = try(aws_lb.vss[0].id, null)
}
output "alb_arn" {
  value = try(aws_lb.vss[0].arn, null)
}
output "alb_dns_name" {
  value = try(aws_lb.vss[0].dns_name, null)
}
output "alb_zone_id" {
  value = try(aws_lb.vss[0].zone_id, null)
}
output "rule_id" {
  value = try(aws_lb_listener_rule.vss[0].id, null)
}
output "rule_arn" {
  value = try(aws_lb_listener_rule.vss[0].arn, null)
}
output "target_id" {
  value = try(aws_lb_target_group.vss[0].id, null)
}
output "target_arn" {
  value = try(aws_lb_target_group.vss[0].arn, null)
}
output "target_name" {
  value = try(aws_lb_target_group.vss[0].name, null)
}
output "listener_http_id" {
  value = try(aws_lb_listener.http[0].id, null)
}
output "listener_http_arn" {
  value = try(aws_lb_listener.http[0].arn, null)
}
output "listener_https_id" {
  value = try(aws_lb_listener.https[0].id, null)
}
output "listener_https_arn" {
  value = try(aws_lb_listener.https[0].arn, null)
}