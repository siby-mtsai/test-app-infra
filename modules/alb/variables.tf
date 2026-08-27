variable "project_name" {
  description = "Project name used for naming and tagging"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID the ALB and target group live in"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "alb_sg_id" {
  description = "Security group ID to attach to the ALB"
  type        = string
}

variable "target_port" {
  description = "Port the client container listens on (target group target port)"
  type        = number
}

variable "health_check_path" {
  description = "Path used by the ALB target group health check"
  type        = string
  default     = "/"
}

variable "server_target_port" {
  description = "Port the server container listens on (server target group target port)"
  type        = number
}

variable "server_health_check_path" {
  description = "Path used by the server ALB target group health check"
  type        = string
  default     = "/health"
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
