#######################################
# VARIABLES FOR THE CLOUDTRAIL PROJECT
#######################################

variable "aws_region" {
  description = "AWS region to deploy CloudTrail"
  type        = string
  default     = "us-east-1"
}

variable "source_account_id" {
  description = "Your AWS source account ID that will send CloudTrail logs"
  type        = string
  default     = "410623213632"
}

variable "target_bucket_name" {
  description = "S3 bucket in target account where CloudTrail logs will be delivered"
  type        = string
  default     = "cloudtrail-P"
}

variable "target_role_arn" {
  description = "Role in the target account used by Terraform to apply bucket policy"
  type        = string
  default     = "arn:aws:iam::650252463562:role/stone-hopper"
}

variable "trail_name" {
  description = "Name of the CloudTrail created in the source account"
  type        = string
  default     = "cloudtrail-to-external"
}
