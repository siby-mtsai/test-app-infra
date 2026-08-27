variable "aws_region" {
  description = "AWS region to deploy the backend resources into"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name used for tagging and naming"
  type        = string
  default     = "faraday-dc2"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name to store Terraform state"
  type        = string
  default     = "faraday-dc2-tfstate"
}

variable "lock_table_name" {
  description = "DynamoDB table name used for Terraform state locking"
  type        = string
  default     = "faraday-dc2-tf-locks"
}
