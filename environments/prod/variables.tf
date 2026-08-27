variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name used for naming and tagging"
  type        = string
  default     = "faraday-dc2"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "prod"
}

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones to spread subnets across (3 required)"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets, one per AZ"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets, one per AZ"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]
}

# -----------------------------------------------------------------------------
# ECR
# -----------------------------------------------------------------------------
variable "ecr_repositories" {
  description = "ECR repository names to create"
  type        = list(string)
  default     = ["client", "server"]
}

# -----------------------------------------------------------------------------
# ECS cluster
# -----------------------------------------------------------------------------
variable "ecs_cluster_name" {
  description = "Name of the ECS Fargate cluster"
  type        = string
  default     = "faraday-cluster"
}

# -----------------------------------------------------------------------------
# Client service (public, behind ALB)
# -----------------------------------------------------------------------------
variable "client_image_tag" {
  description = "Image tag to deploy for the client service (CI/CD updates this in practice)"
  type        = string
  default     = "latest"
}

variable "client_container_port" {
  description = "Port the client container listens on"
  type        = number
  default     = 3000
}

variable "client_cpu" {
  description = "Fargate CPU units for the client task"
  type        = number
  default     = 256
}

variable "client_memory" {
  description = "Fargate memory (MiB) for the client task"
  type        = number
  default     = 512
}

variable "client_desired_count" {
  description = "Desired task count for the client service"
  type        = number
  default     = 2
}

variable "client_health_check_path" {
  description = "ALB health check path for the client service"
  type        = string
  default     = "/"
}

# -----------------------------------------------------------------------------
# Server service (private)
# -----------------------------------------------------------------------------
variable "server_image_tag" {
  description = "Image tag to deploy for the server service (CI/CD updates this in practice)"
  type        = string
  default     = "latest"
}

variable "server_container_port" {
  description = "Port the server container listens on"
  type        = number
  default     = 8080
}

variable "server_cpu" {
  description = "Fargate CPU units for the server task"
  type        = number
  default     = 256
}

variable "server_memory" {
  description = "Fargate memory (MiB) for the server task"
  type        = number
  default     = 512
}

variable "server_desired_count" {
  description = "Desired task count for the server service"
  type        = number
  default     = 2
}

# -----------------------------------------------------------------------------
# GitHub Actions OIDC
# -----------------------------------------------------------------------------
variable "github_org" {
  description = "GitHub organization or username"
  type        = string
}

variable "github_repos" {
  description = "GitHub repository names allowed to assume the deploy role (one per repo, e.g. client and server repos)"
  type        = list(string)
}

variable "github_branches" {
  description = "Branches allowed to assume the deploy role"
  type        = list(string)
  default     = ["main"]
}

variable "create_oidc_provider" {
  description = "Set false if the GitHub OIDC provider already exists in this AWS account"
  type        = bool
  default     = true
}

variable "github_org_id" {
  description = "Numeric GitHub organization/owner ID (for immutable OIDC subject claim format)"
  type        = string
}