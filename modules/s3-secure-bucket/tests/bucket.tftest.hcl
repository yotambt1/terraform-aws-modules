mock_provider "aws" {
  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::test-bucket-123"
    }
  }
}

variables {
  name = "test-bucket-123"
}

run "secure_defaults" {
  command = apply

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls && aws_s3_bucket_public_access_block.this.restrict_public_buckets
    error_message = "public access must be blocked"
  }
  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "versioning must be on"
  }
  assert {
    condition     = output.encryption == "SSE-S3"
    error_message = "default encryption should be SSE-S3"
  }
  assert {
    condition     = jsondecode(aws_s3_bucket_policy.tls_only.policy).Statement[0].Condition.Bool["aws:SecureTransport"] == "false"
    error_message = "bucket policy must deny non-TLS requests"
  }
  assert {
    condition     = length(aws_s3_bucket_logging.this) == 0
    error_message = "access logging is off unless a log bucket is given"
  }
}

run "kms_encryption" {
  command = plan
  variables {
    kms_key_arn = "arn:aws:kms:eu-central-1:111122223333:key/abcd"
  }

  assert {
    condition     = output.encryption == "SSE-KMS"
    error_message = "a KMS key should switch encryption to SSE-KMS"
  }
}

run "rejects_invalid_name" {
  command = plan
  variables {
    name = "Not_Valid"
  }
  expect_failures = [var.name]
}
