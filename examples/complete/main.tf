# Everything a small team needs to ship containers from GitHub to AWS:
# a VPC, an ECR repo per service, a bucket for artifacts and a CI role with no stored keys.
terraform {
  required_version = ">= 1.7"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
  default_tags {
    tags = { Project = "demo", ManagedBy = "terraform" }
  }
}

module "vpc" {
  source           = "../../modules/vpc"
  name             = "demo"
  cidr             = "10.40.0.0/16"
  azs              = ["eu-central-1a", "eu-central-1b", "eu-central-1c"]
  nat_gateway_mode = "single"
}

module "ecr" {
  source   = "../../modules/ecr-repository"
  for_each = toset(["catalog", "orders"])
  name     = "demo-${each.key}"
}

module "artifacts" {
  source = "../../modules/s3-secure-bucket"
  name   = "demo-artifacts-change-me-123"
}

module "ci_role" {
  source            = "../../modules/github-oidc-role"
  role_name         = "demo-github-deploy"
  github_repository = "yotambt1/eks-gitops-platform"
  allowed_refs      = ["refs/heads/main"]
  inline_policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability", "ecr:InitiateLayerUpload", "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload", "ecr:PutImage", "ecr:BatchGetImage",
        ]
        Resource = [for r in module.ecr : r.repository_arn]
      },
    ]
  })
}

output "ci_role_arn" {
  value = module.ci_role.role_arn
}

output "ecr_urls" {
  value = { for k, r in module.ecr : k => r.repository_url }
}

output "private_subnets" {
  value = module.vpc.private_subnet_ids
}
