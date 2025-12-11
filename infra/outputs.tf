##########################
# OUTPUTS
##########################

output "cloudtrail_name" {
  description = "The name of the CloudTrail created in your source AWS account"
  value       = aws_cloudtrail.external_trail.name
}

output "cloudtrail_bucket" {
  description = "The target bucket where CloudTrail will deliver logs"
  value       = var.target_bucket_name
}

output "bucket_policy_status" {
  description = "ID of the bucket policy applied in the target account"
  value       = aws_s3_bucket_policy.cloudtrail_policy.id
}

output "source_account_id" {
  description = "Your source AWS account used for CloudTrail"
  value       = var.source_account_id
}
