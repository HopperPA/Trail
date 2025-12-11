terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }
}

###############################
# PROVIDERS
###############################

# Source account provider (uses IAM user keys from GitHub Secrets)
provider "aws" {
  region = "us-east-1"
}

# Target account provider (assume stone-hopper role)
provider "aws" {
  alias  = "target"
  region = "us-east-1"

  assume_role {
    role_arn     = "arn:aws:iam::650252463562:role/stone-hopper"
    session_name = "terraform-target-policy-apply"
  }
}

###############################
# VARIABLES
###############################

variable "source_account_id" {
  default = "410623213632"
}

variable "target_bucket_name" {
  default = "cloudtrail-P"
}

variable "trail_name" {
  default = "cloudtrail-to-external"
}

###############################
# TARGET ACCOUNT — S3 BUCKET POLICY
###############################

resource "aws_s3_bucket_policy" "cloudtrail_policy" {
  provider = aws.target
  bucket   = var.target_bucket_name

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid = "AWSCloudTrailWrite",
        Effect = "Allow",
        Principal = { Service = "cloudtrail.amazonaws.com" },
        Action = [
          "s3:GetBucketAcl",
          "s3:PutObject"
        ],
        Resource = [
          "arn:aws:s3:::${var.target_bucket_name}",
          "arn:aws:s3:::${var.target_bucket_name}/AWSLogs/${var.source_account_id}/*"
        ],
        Condition = {
          StringEquals = { "aws:SourceAccount" = var.source_account_id },
          ArnLike      = { "aws:SourceArn" = "arn:aws:cloudtrail:*:${var.source_account_id}:trail/*" }
        }
      }
    ]
  })
}

###############################
# SOURCE ACCOUNT — CLOUDTRAIL
###############################

resource "aws_cloudtrail" "external_trail" {
  name                          = var.trail_name
  s3_bucket_name                = var.target_bucket_name
  s3_key_prefix                 = "AWSLogs/${var.source_account_id}/CloudTrail"
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true
}

###############################
# START LOGGING (ENSURE TRAIL BEGINS)
###############################

resource "null_resource" "start_logging" {
  depends_on = [aws_cloudtrail.external_trail]

  provisioner "local-exec" {
    command = "aws cloudtrail start-logging --name ${var.trail_name}"
  }
}
