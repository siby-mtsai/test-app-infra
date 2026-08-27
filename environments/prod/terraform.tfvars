aws_region   = "ap-south-1"
project_name = "faraday-dc2"
environment  = "prod"

# Networking
vpc_cidr              = "10.0.0.0/16"
azs                   = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
public_subnet_cidrs   = ["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs  = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]

# ECR
ecr_repositories = ["client", "server"]

# ECS cluster
ecs_cluster_name = "faraday-cluster"

# Client service (public, behind ALB)
client_image_tag         = "latest"
client_container_port    = 3000
client_cpu                = 256
client_memory              = 512
client_desired_count      = 2
client_health_check_path = "/"

# Server service (private)
server_image_tag       = "latest"
server_container_port  = 8080
server_cpu               = 256
server_memory             = 512
server_desired_count     = 2

# GitHub Actions OIDC - update these to match your repos
github_org           = "siby-mtsai"
github_org_id        = "289246371"
github_repos         = ["test-app-client", "test-app-server"]
github_branches      = ["main"]
create_oidc_provider = true
