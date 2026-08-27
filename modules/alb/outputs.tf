output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.this.dns_name
}

output "target_group_arn" {
  description = "ARN of the client target group"
  value       = aws_lb_target_group.client.arn
}

output "server_target_group_arn" {
  description = "ARN of the server target group"
  value       = aws_lb_target_group.server.arn
}
