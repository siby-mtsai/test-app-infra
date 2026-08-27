variable "cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days for ECS container logs"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
