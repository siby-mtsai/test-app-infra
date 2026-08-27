data "aws_caller_identity" "current" {}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  ecs_service_arns = [
    "arn:aws:ecs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:service/${module.ecs_cluster.cluster_name}/${module.client_service.service_name}",
    "arn:aws:ecs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:service/${module.ecs_cluster.cluster_name}/${module.server_service.service_name}",
  ]
}

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  project_name          = var.project_name
  vpc_cidr              = var.vpc_cidr
  azs                   = var.azs
  public_subnet_cidrs   = var.public_subnet_cidrs
  private_subnet_cidrs  = var.private_subnet_cidrs
  tags                  = local.common_tags
}

module "security_groups" {
  source = "../../modules/security-groups"

  project_name           = var.project_name
  vpc_id                 = module.vpc.vpc_id
  client_container_port  = var.client_container_port
  server_container_port  = var.server_container_port
  tags                   = local.common_tags
}

# Internal service discovery namespace so the client service can resolve
# server-service.faraday-dc2.internal from inside the VPC.
resource "aws_service_discovery_private_dns_namespace" "internal" {
  name        = "${var.project_name}.internal"
  description = "Private DNS namespace for ${var.project_name} internal services"
  vpc         = module.vpc.vpc_id

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# ECR
# -----------------------------------------------------------------------------
module "ecr" {
  source = "../../modules/ecr"

  project_name         = var.project_name
  repositories         = var.ecr_repositories
  image_tag_mutability = "MUTABLE"
  tags                 = local.common_tags
}

# -----------------------------------------------------------------------------
# ECS cluster
# -----------------------------------------------------------------------------
module "ecs_cluster" {
  source = "../../modules/ecs-cluster"

  cluster_name = var.ecs_cluster_name
  tags         = local.common_tags
}

# -----------------------------------------------------------------------------
# ALB (for the client service)
# -----------------------------------------------------------------------------
module "alb" {
  source = "../../modules/alb"

  project_name             = var.project_name
  vpc_id                   = module.vpc.vpc_id
  public_subnet_ids        = module.vpc.public_subnet_ids
  alb_sg_id                = module.security_groups.alb_sg_id
  target_port              = var.client_container_port
  health_check_path        = var.client_health_check_path
  server_target_port       = var.server_container_port
  server_health_check_path = "/health"
  tags                     = local.common_tags
}

# -----------------------------------------------------------------------------
# client-service - public subnets, behind the ALB
# -----------------------------------------------------------------------------
module "client_service" {
  source = "../../modules/ecs-service"

  project_name    = var.project_name
  service_name    = "client-service"
  aws_region      = var.aws_region
  cluster_id      = module.ecs_cluster.cluster_id
  container_image = "${module.ecr.repository_urls["client"]}:${var.client_image_tag}"
  container_port  = var.client_container_port
  cpu             = var.client_cpu
  memory          = var.client_memory
  desired_count   = var.client_desired_count

  subnet_ids          = module.vpc.public_subnet_ids
  security_group_ids  = [module.security_groups.client_service_sg_id]
  assign_public_ip    = true

  log_group_name    = module.ecs_cluster.client_log_group_name
  target_group_arn  = module.alb.target_group_arn

  environment = [
    {
      name  = "SERVER_INTERNAL_URL"
      value = "http://server-service.${aws_service_discovery_private_dns_namespace.internal.name}:${var.server_container_port}"
    }
  ]

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# server-service - private subnets, no public exposure
# -----------------------------------------------------------------------------
module "server_service" {
  source = "../../modules/ecs-service"

  project_name    = var.project_name
  service_name    = "server-service"
  aws_region      = var.aws_region
  cluster_id      = module.ecs_cluster.cluster_id
  container_image = "${module.ecr.repository_urls["server"]}:${var.server_image_tag}"
  container_port  = var.server_container_port
  cpu             = var.server_cpu
  memory          = var.server_memory
  desired_count   = var.server_desired_count

  subnet_ids          = module.vpc.private_subnet_ids
  security_group_ids  = [module.security_groups.server_service_sg_id]
  assign_public_ip    = false

  log_group_name = module.ecs_cluster.server_log_group_name
  target_group_arn = module.alb.server_target_group_arn

  environment = [
    {
      name  = "PORT"
      value = tostring(var.server_container_port)
    }
  ]

  service_discovery_namespace_id = aws_service_discovery_private_dns_namespace.internal.id
  enable_service_discovery       = true

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# GitHub Actions OIDC role - push to ECR, deploy to ECS
# -----------------------------------------------------------------------------
module "github_oidc" {
  source = "../../modules/iam-github-oidc"

  project_name         = var.project_name
  github_org           = var.github_org
  github_org_id        = var.github_org_id
  github_repos         = var.github_repos
  github_branches      = var.github_branches
  create_oidc_provider = var.create_oidc_provider

  ecr_repository_arns = values(module.ecr.repository_arns)
  ecs_cluster_arn     = module.ecs_cluster.cluster_arn
  ecs_service_arns    = local.ecs_service_arns
  task_execution_role_arns = [
    module.client_service.execution_role_arn,
    module.client_service.task_role_arn,
    module.server_service.execution_role_arn,
    module.server_service.task_role_arn,
  ]

  tags = local.common_tags
}
