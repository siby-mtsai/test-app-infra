output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "ecr_repository_urls" {
  description = "ECR repository URLs"
  value       = module.ecr.repository_urls
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs_cluster.cluster_name
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB (client-service entrypoint)"
  value       = module.alb.alb_dns_name
}

output "client_service_name" {
  description = "Name of the client ECS service"
  value       = module.client_service.service_name
}

output "server_service_name" {
  description = "Name of the server ECS service"
  value       = module.server_service.service_name
}

output "github_actions_role_arn" {
  description = "IAM role ARN for GitHub Actions to assume via OIDC"
  value       = module.github_oidc.github_actions_role_arn
}

output "internal_service_discovery_namespace" {
  description = "Private DNS namespace for internal service-to-service calls"
  value       = aws_service_discovery_private_dns_namespace.internal.name
}
