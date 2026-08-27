# faraday-dc2 — Terraform Infrastructure

Modular Terraform project for the **faraday-dc2** platform on AWS, region
**ap-south-1**. Deploys a VPC, ECR, an ECS Fargate cluster with two services
(a public `client-service` behind an ALB and a private `server-service`),
and a GitHub Actions OIDC role for CI/CD.

## Architecture

```
                         Internet
                            │
                      ┌─────▼─────┐
                      │    ALB    │  (public subnets)
                      └─────┬─────┘
                            │
                 ┌──────────▼──────────┐
                 │   client-service     │  (public subnets, Fargate)
                 │   ECR: faraday-dc2/client
                 └──────────┬──────────┘
                            │  http://server-service.faraday-dc2.internal
                 ┌──────────▼──────────┐
                 │   server-service     │  (private subnets, Fargate)
                 │   ECR: faraday-dc2/server
                 └──────────┬──────────┘
                            │
                      ┌─────▼─────┐
                      │    NAT     │  (single NAT GW, in public subnet)
                      └───────────┘

VPC spans 3 AZs in ap-south-1, each with one public + one private subnet.
Cluster name: faraday-cluster
```

Everything is tagged `Project = faraday-dc2`.

## Folder structure

```
faraday-terraform/
├── bootstrap/                    # Run ONCE, manually, with local state
│   ├── main.tf                   # S3 bucket + DynamoDB lock table
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars
│
├── environments/
│   └── prod/                     # Root module for the prod environment
│       ├── main.tf                # Wires all modules together
│       ├── providers.tf           # AWS provider + partial S3 backend
│       ├── backend.tf             # Backend documentation
│       ├── backend.conf.example   # Copy to backend.conf and fill in
│       ├── variables.tf
│       ├── terraform.tfvars
│       └── outputs.tf
│
├── modules/
│   ├── vpc/                      # VPC, subnets (3 AZs), IGW, single NAT GW
│   ├── security-groups/          # ALB / client / server security groups
│   ├── ecr/                      # ECR repos (client, server) + lifecycle policy
│   ├── ecs-cluster/               # faraday-cluster + CloudWatch log groups
│   ├── alb/                      # Public ALB + target group + listener
│   ├── ecs-service/                # Reusable Fargate service (used for both
│   │                                 client-service and server-service)
│   └── iam-github-oidc/          # GitHub Actions OIDC provider + deploy role
│
├── .gitignore
└── README.md
```

## Prerequisites

- Terraform >= 1.5
- AWS CLI configured with credentials that can create the resources below
- An AWS account in (or with access to) `ap-south-1`

## 1. Bootstrap the remote state backend (once)

This creates the S3 bucket + DynamoDB table used to store/lock Terraform
state for everything else. It intentionally uses **local** state itself
(chicken-and-egg problem) — keep `bootstrap/terraform.tfstate` somewhere
safe (or just re-run bootstrap; the resources have `prevent_destroy` set).

### Option A — run locally

```bash
cd bootstrap
terraform init
terraform apply
terraform output backend_config_snippet
```

### Option B — run via GitHub Actions

A ready-to-use workflow is in `.github-workflows-examples/bootstrap.yml` —
copy it to `.github/workflows/bootstrap.yml` in this repo. Because the
GitHub OIDC role (`faraday-dc2-github-actions-role`) doesn't exist until
*after* `environments/prod` is applied, this workflow can't use it — it's
the one place in this project that needs static AWS credentials:

1. Create a narrowly-scoped IAM user for this one job (policy in
   `.github-workflows-examples/bootstrap-iam-policy.json` — just enough to
   create the state bucket and lock table, nothing else).
2. Add its access key as repo secrets: `BOOTSTRAP_AWS_ACCESS_KEY_ID`,
   `BOOTSTRAP_AWS_SECRET_ACCESS_KEY`.
3. In **Settings → Environments**, create an environment named `bootstrap`
   and add yourself as a required reviewer — this workflow only ever runs
   on `workflow_dispatch`, so the approval gate stops it firing by
   accident.
4. Run the workflow from the Actions tab.

Since bootstrap's own state can't live in the bucket it's creating on the
very first run, the workflow copies `terraform.tfstate` into
`s3://faraday-dc2-tfstate/bootstrap/terraform.tfstate` right after
`apply`, and restores it from there at the start of each run — so re-runs
are idempotent instead of trying to recreate the bucket.

Once it succeeds, check the job summary for the `backend_config_snippet`
output and copy it into `environments/prod/backend.conf`
(use `backend.conf.example` as a starting point):

```bash
cp environments/prod/backend.conf.example environments/prod/backend.conf
# edit backend.conf with the bucket/table names from the job summary
```

> If `faraday-dc2-tfstate` is already taken (S3 bucket names are global),
> change `state_bucket_name` in `bootstrap/terraform.tfvars` (and the
> `TF_STATE_BUCKET` env var in the workflow, and the bucket ARN in the IAM
> policy) first.

> **Note on `environments/prod`'s first apply:** it also can't use the
> GitHub OIDC role yet, since that role is one of the things it creates.
> Run the first `terraform apply` for `environments/prod` locally (or via
> a similarly gated workflow using the same static credentials). After
> that succeeds, `faraday-dc2-github-actions-role` exists and your
> client/server deploy workflows can use it as already configured.

## 2. Deploy the main infrastructure

```bash
cd ../environments/prod
terraform init -backend-config=backend.conf
```

Edit `terraform.tfvars` and set:

- `github_org` / `github_repos` — your GitHub org and repo names (one per
  repo, e.g. `["faraday-client", "faraday-server"]`), so the OIDC trust
  policy only allows *your* repos to assume the deploy role
- `github_branches` — branches allowed to deploy (default `["main"]`)

Then:

```bash
terraform plan
terraform apply
```

This creates:

- VPC (`10.0.0.0/16`) with 3 public + 3 private subnets across
  `ap-south-1a/b/c`, one Internet Gateway, and a single NAT Gateway
- ECR repositories: `faraday-dc2/client`, `faraday-dc2/server`
- ECS Fargate cluster `faraday-cluster` (with Container Insights on)
- `client-service`: public subnets, fronted by an ALB on port 80
- `server-service`: private subnets, reachable internally at
  `http://server-service.faraday-dc2.internal:8080` via Cloud Map
- IAM role for GitHub Actions (OIDC) scoped to push to the two ECR repos
  and update the two ECS services

## 3. Push images and deploy

The task definitions are seeded with the `:latest` tag on first apply. Build
and push real images, then update the running services from CI/CD (see
sample GitHub Actions workflow below) — Terraform intentionally
`ignore_changes` on `task_definition`/`desired_count` for both services so
CI/CD can own deployments without fighting Terraform.

```bash
aws ecr get-login-password --region ap-south-1 \
  | docker login --username AWS --password-stdin <account-id>.dkr.ecr.ap-south-1.amazonaws.com

docker build -t <account-id>.dkr.ecr.ap-south-1.amazonaws.com/faraday-dc2/client:latest ./client
docker push <account-id>.dkr.ecr.ap-south-1.amazonaws.com/faraday-dc2/client:latest
```

### Sample GitHub Actions job using the OIDC role

```yaml
permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::<account-id>:role/faraday-dc2-github-actions-role
          aws-region: ap-south-1

      - uses: aws-actions/amazon-ecr-login@v2

      - run: |
          docker build -t <ecr-url>/faraday-dc2/client:${{ github.sha }} ./client
          docker push <ecr-url>/faraday-dc2/client:${{ github.sha }}

      - run: |
          aws ecs update-service \
            --cluster faraday-cluster \
            --service faraday-dc2-client-service \
            --force-new-deployment
```

(Grab the exact role ARN from `terraform output github_actions_role_arn`.)

## Notes / production hardening ideas

- The ALB listener is HTTP only (port 80). For production, add an ACM
  certificate + HTTPS listener (443) and redirect 80 → 443 in `modules/alb`.
- A single NAT Gateway is used to keep cost down, per the requirements —
  for higher availability, switch to one NAT Gateway per AZ in
  `modules/vpc`.
- ECS task roles (`modules/ecs-service`) are created empty; attach
  least-privilege policies for whatever AWS APIs your app code actually
  calls (S3, SQS, Secrets Manager, etc.).
- Consider AWS Secrets Manager / SSM Parameter Store + `secrets` block in
  the task definition instead of plain `environment` variables for
  anything sensitive.
- `terraform.tfvars` in `environments/prod` is safe to commit (no secrets),
  but double check before committing `backend.conf` if your bucket/table
  names are considered sensitive.
