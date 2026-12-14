mock_provider "aws" {}

variables {
  name = "shop-orders"
}

run "immutable_scanned_and_cleaned_up" {
  command = plan

  assert {
    condition     = aws_ecr_repository.this.image_tag_mutability == "IMMUTABLE"
    error_message = "tags must be immutable"
  }
  assert {
    condition     = aws_ecr_repository.this.image_scanning_configuration[0].scan_on_push
    error_message = "scan on push must be on"
  }
  assert {
    condition     = length(jsondecode(aws_ecr_lifecycle_policy.this.policy).rules) == 2
    error_message = "expected 2 lifecycle rules"
  }
  assert {
    condition     = length(aws_ecr_repository_policy.pull) == 0
    error_message = "no repository policy unless cross-account pull is requested"
  }
}
