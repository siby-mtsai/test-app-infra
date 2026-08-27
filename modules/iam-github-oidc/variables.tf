variable "github_org_id" {
  description = "Numeric GitHub organization/owner ID, used for the immutable OIDC subject claim format (e.g. \"289246371\")"
  type        = string
}

variable "project_name" {
  description = "Project name used for naming and tagging"
  type        = string
}

variable "github_org" {
  description = "GitHub organization or username that owns the repository"
  type        = string
}

variable "github_repos" {
  description = "GitHub repository names (without org prefix) allowed to assume this role, e.g. [\"faraday-client\", \"faraday-server\"]"
  type        = list(string)
}

variable "github_branches" {
  description = "Branches allowed to assume this role via OIDC (e.g. [\"main\"]). Use [\"*\"] to allow any branch."
  type        = list(string)
  default     = ["main"]
}

variable "create_oidc_provider" {
  description = "Whether to create the GitHub Actions OIDC provider. Set to false if it already exists in this AWS account."
  type        = bool
  default     = true
}

variable "ecr_repository_arns" {
  description = "ECR repository ARNs the role is allowed to push/pull"
  type        = list(string)
}

variable "ecs_cluster_arn" {
  description = "ECS cluster ARN the role is allowed to deploy into"
  type        = string
}

variable "ecs_service_arns" {
  description = "ECS service ARNs the role is allowed to update"
  type        = list(string)
}

variable "task_execution_role_arns" {
  description = "Task execution/task role ARNs GitHub Actions must be able to pass to ECS"
  type        = list(string)
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
