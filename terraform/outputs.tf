output "data_bucket" {
  description = "Name of the encrypted application data bucket."
  value       = aws_s3_bucket.data.id
}

output "log_bucket" {
  description = "Name of the access-log and CloudTrail bucket."
  value       = aws_s3_bucket.logs.id
}

output "kms_key_arn" {
  description = "ARN of the customer-managed KMS key."
  value       = aws_kms_key.main.arn
}

output "app_role_arn" {
  description = "ARN of the least-privilege application role."
  value       = aws_iam_role.app.arn
}

output "security_alerts_topic" {
  description = "SNS topic that receives security alarms."
  value       = aws_sns_topic.security_alerts.arn
}
