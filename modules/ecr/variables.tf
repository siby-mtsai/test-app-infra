variable "project_name" {
  description = "Project name used for naming and tagging"
  type        = string
}

variable "repositories" {
  description = "List of ECR repository names to create"
  type        = list(string)
}

variable "image_tag_mutability" {
  description = "IMMUTABLE or MUTABLE"
  type        = string
  default     = "IMMUTABLE"
}

variable "max_image_count" {
  description = "Number of most recent images to keep before expiring older ones"
  type        = number
  default     = 15
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
