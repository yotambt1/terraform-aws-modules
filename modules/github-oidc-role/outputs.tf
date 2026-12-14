output "role_arn" {
  description = "Put this in the workflow: aws-actions/configure-aws-credentials -> role-to-assume."
  value       = aws_iam_role.this.arn
}

output "allowed_subjects" {
  value = local.subjects
}
