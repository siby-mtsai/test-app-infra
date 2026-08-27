variable "project_name" {
  description = "Project name used for naming and tagging"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID to create the security groups in"
  type        = string
}

variable "client_container_port" {
  description = "Port the client container listens on"
  type        = number
}

variable "server_container_port" {
  description = "Port the server container listens on"
  type        = number
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
