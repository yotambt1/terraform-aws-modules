# terraform-aws-modules

[![CI](https://github.com/yotambt1/terraform-aws-modules/actions/workflows/ci.yml/badge.svg)](https://github.com/yotambt1/terraform-aws-modules/actions/workflows/ci.yml) ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

Small, secure-by-default Terraform modules for AWS (provider v6). Each one is unit-tested with `terraform test` against a **mocked AWS provider**, so the tests run in CI with no AWS account and no credentials. Every module is also linted with TFLint and scanned with Checkov.

| Module | What you get by default |
|---|---|
| [`vpc`](modules/vpc) | Public + private subnets across 2–3 AZs, NAT `none` / `single` / `per_az`, per-AZ private route tables, VPC flow logs to CloudWatch, the default security group locked down, EKS subnet tags |
| [`s3-secure-bucket`](modules/s3-secure-bucket) | Public access blocked, ACLs disabled (owner enforced), versioning, SSE-S3 or SSE-KMS, TLS-only bucket policy, lifecycle for old versions and failed multipart uploads, optional access logging |
| [`github-oidc-role`](modules/github-oidc-role) | An IAM role that GitHub Actions can assume **without stored AWS keys**. Trust is limited to one repo and the branches, tags or environments you list; `*` is rejected |
| [`ecr-repository`](modules/ecr-repository) | Immutable tags, scan on push, lifecycle (expire untagged, keep the last N), optional KMS and cross-account pull |

## Example

[`examples/complete`](examples/complete) wires them together: a VPC, an ECR repo per service, an artifacts bucket, and a CI role that can push only to those repos.

```hcl
module "ci_role" {
  source            = "github.com/yotambt1/terraform-aws-modules//modules/github-oidc-role"
  role_name         = "deploy"
  github_repository = "yotambt1/eks-gitops-platform"
  allowed_refs      = ["refs/heads/main", "environment:production"]
  inline_policy_json = jsonencode({ ... })   # only what the workflow needs
}
```
Then in the workflow:
```yaml
permissions: { id-token: write, contents: read }
steps:
  - uses: aws-actions/configure-aws-credentials@v6
    with: { role-to-assume: <module output role_arn>, aws-region: eu-central-1 }
```

## Tests

```bash
cd modules/vpc && terraform init && terraform test
```

The tests check behavior, not syntax:
- `vpc`: subnet math per AZ; NAT count and routes for each mode; no public IPs on launch; flow logs on; a single AZ is rejected
- `s3-secure-bucket`: public access blocked; versioning on; the bucket policy denies `aws:SecureTransport = false`; KMS switches encryption mode; invalid bucket names are rejected
- `github-oidc-role`: trust is scoped to `repo:owner/repo:ref:refs/heads/main`; audience is `sts.amazonaws.com`; environment and tag subjects are built correctly; a `*` ref is rejected; reusing an existing provider requires its ARN
- `ecr-repository`: tags immutable; scanning on; 2 lifecycle rules; no repository policy unless asked

## CI

| Job | |
|---|---|
| modules (matrix) | `terraform fmt -check`, `validate`, `test` for each module |
| example | `validate` for the composed example |
| lint | TFLint with the AWS ruleset |
| security | Checkov: 77 checks pass. 4 are skipped on purpose, each with its reason in [`.checkov.yaml`](.checkov.yaml) |

## Cost notes
- NAT gateways are the main fixed cost. `single` is one NAT for the whole VPC; `per_az` triples it for zone resilience; `none` is free, but private subnets then have no internet access.
- Flow logs are billed per GB ingested into CloudWatch, so the default retention is 30 days.

## Limits
- These modules have not been applied to a live AWS account; they're validated by tests, linting and static analysis.
- No `terraform-docs` generated tables yet; inputs are documented in each `variables.tf`.
