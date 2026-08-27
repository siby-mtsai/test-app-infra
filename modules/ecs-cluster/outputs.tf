output "cluster_id" {
  description = "ID of the ECS cluster"
  value       = aws_ecs_cluster.this.id
}

output "cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.this.name
}

output "cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.this.arn
}

output "client_log_group_name" {
  description = "CloudWatch log group for the client service"
  value       = aws_cloudwatch_log_group.client.name
}

output "server_log_group_name" {
  description = "CloudWatch log group for the server service"
  value       = aws_cloudwatch_log_group.server.name
}
