variable "project_name" {
  description = "Project name used for naming and tagging"
  type        = string
}

variable "service_name" {
  description = "Name of the ECS service (e.g. client-service, server-service)"
  type        = string
}

variable "aws_region" {
  description = "AWS region (used for the awslogs driver configuration)"
  type        = string
}

variable "cluster_id" {
  description = "ECS cluster ID/ARN to deploy the service into"
  type        = string
}

variable "container_image" {
  description = "Full ECR image URI (repository_url:tag) for the container"
  type        = string
}

variable "container_port" {
  description = "Port exposed by the container"
  type        = number
}

variable "cpu" {
  description = "Fargate task CPU units"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Fargate task memory (MiB)"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Desired number of running tasks"
  type        = number
  default     = 1
}

variable "subnet_ids" {
  description = "Subnets the ECS service's ENIs are placed in"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs attached to the service ENIs"
  type        = list(string)
}

variable "assign_public_ip" {
  description = "Whether to assign a public IP to the task ENIs (true for public-subnet services)"
  type        = bool
  default     = false
}

variable "log_group_name" {
  description = "CloudWatch log group name for the container logs"
  type        = string
}

variable "environment" {
  description = "List of environment variables passed to the container"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "target_group_arn" {
  description = "ALB target group ARN to attach the service to. Leave empty for services without a load balancer."
  type        = string
  default     = ""
}

variable "health_check_grace_period_seconds" {
  description = "Grace period before ALB health checks count against the service (only used when target_group_arn is set)"
  type        = number
  default     = 60
}

variable "service_discovery_namespace_id" {
  description = "Cloud Map private DNS namespace ID to register this service in. Only used when enable_service_discovery is true."
  type        = string
  default     = null
}

variable "enable_service_discovery" {
  description = "Whether to register this service with Cloud Map. Must be a literal true/false (not derived from a resource attribute), since it drives a count that Terraform needs to know before apply."
  type        = bool
  default     = false
}

variable "enable_execute_command" {
  description = "Enable ECS Exec for debugging into running tasks"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
