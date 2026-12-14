output "bucket_id" {
  value = aws_s3_bucket.this.id
}

output "bucket_arn" {
  value = aws_s3_bucket.this.arn
}

output "encryption" {
  value = var.kms_key_arn == null ? "SSE-S3" : "SSE-KMS"
}
