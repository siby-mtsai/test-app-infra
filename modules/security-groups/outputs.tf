output "alb_sg_id" {
  description = "Security group ID for the ALB"
  value       = aws_security_group.alb.id
}

output "client_service_sg_id" {
  description = "Security group ID for the client ECS service"
  value       = aws_security_group.client_service.id
}

output "server_service_sg_id" {
  description = "Security group ID for the server ECS service"
  value       = aws_security_group.server_service.id
}
