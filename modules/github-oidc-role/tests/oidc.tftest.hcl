mock_provider "aws" {
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
    }
  }
}

variables {
  role_name         = "deploy"
  github_repository = "yotambt1/eks-gitops-platform"
}

run "trust_is_scoped_to_repo_and_branch" {
  command = apply

  assert {
    condition     = output.allowed_subjects == ["repo:yotambt1/eks-gitops-platform:ref:refs/heads/main"]
    error_message = "default should only trust main of this repo"
  }
  assert {
    condition = jsondecode(aws_iam_role.this.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:aud"] == "sts.amazonaws.com"
    error_message = "audience must be sts.amazonaws.com"
  }
}

run "environments_and_tags" {
  command = plan
  variables {
    allowed_refs = ["environment:production", "refs/tags/v*"]
  }

  assert {
    condition = output.allowed_subjects == [
      "repo:yotambt1/eks-gitops-platform:environment:production",
      "repo:yotambt1/eks-gitops-platform:ref:refs/tags/v*",
    ]
    error_message = "environment and tag subjects are built wrong"
  }
}

run "wildcard_ref_is_rejected" {
  command = plan
  variables {
    allowed_refs = ["*"]
  }
  expect_failures = [var.allowed_refs]
}

run "existing_provider_requires_arn" {
  command = plan
  variables {
    create_oidc_provider = false
  }
  expect_failures = [aws_iam_role.this]
}
