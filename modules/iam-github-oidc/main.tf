# -----------------------------------------------------------------------------
# GitHub Actions OIDC provider
# Create only once per AWS account - set create_oidc_provider = false on
# subsequent projects/environments that share the account.
# -----------------------------------------------------------------------------
resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]

  # GitHub's OIDC token signing certificate thumbprints (root CA thumbprints,
  # kept in sync by AWS/GitHub - both current values included for safety).
  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1",
    "1c58a3a8518e8759bf075b76b750d4f2df264fcd",
  ]

  tags = merge(var.tags, {
    Name = "github-actions-oidc"
  })
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 0 : 1
  url   = "https://token.actions.githubusercontent.com"
}

locals {
  oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.github[0].arn

  # Build the list of allowed subjects, one per repo x branch, using GitHub's
  # immutable subject claim format (owner_id/repo_id embedded via @), e.g.
  # repo:my-org@289246371/faraday-server@1348141600:ref:refs/heads/main
  # Map each repo name to its numeric GitHub repo ID here.
  github_repo_ids = {
    "test-app-server" = "1348141600"
    "test-app-client" = "1348140851"
  }

  allowed_subjects = flatten([
    for repo in var.github_repos : [
      for branch in var.github_branches :
      "repo:${var.github_org}@${var.github_org_id}/${repo}@${local.github_repo_ids[repo]}:ref:refs/heads/${branch}"
    ]
  ])
}

# -----------------------------------------------------------------------------
# Trust policy - only the specified GitHub repo/branches can assume this role
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity", "sts:TagSession"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = local.allowed_subjects
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "${var.project_name}-github-actions-role"
  assume_role_policy = data.aws_iam_policy_document.trust.json
  max_session_duration = 3600

  tags = merge(var.tags, {
    Name = "${var.project_name}-github-actions-role"
  })
}

# -----------------------------------------------------------------------------
# Permissions - push/pull ECR images and deploy to ECS
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "permissions" {
  statement {
    sid     = "ECRAuth"
    effect  = "Allow"
    actions = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "ECRPushPull"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeRepositories",
      "ecr:DescribeImages",
    ]
    resources = var.ecr_repository_arns
  }

  statement {
    sid    = "ECSTaskDefinitions"
    effect = "Allow"
    actions = [
      "ecs:RegisterTaskDefinition",
      "ecs:DeregisterTaskDefinition",
      "ecs:DescribeTaskDefinition",
      "ecs:ListTaskDefinitions",
      "ecs:DescribeTasks",
      "ecs:ListTasks",
    ]
    # These ECS actions do not reliably support resource-level restrictions.
    resources = ["*"]
  }

  statement {
    sid    = "ECSDeployScoped"
    effect = "Allow"
    actions = [
      "ecs:UpdateService",
      "ecs:DescribeServices",
    ]
    resources = concat(var.ecs_service_arns, [var.ecs_cluster_arn])
  }

  statement {
    sid    = "PassRolesToECS"
    effect = "Allow"
    actions = ["iam:PassRole"]
    resources = var.task_execution_role_arns
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "${var.project_name}-github-actions-policy"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.permissions.json
}
