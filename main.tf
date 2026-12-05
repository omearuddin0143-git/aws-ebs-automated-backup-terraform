terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# 1. Create a Free-Tier 8GB EBS Volume tagged for daily backups
resource "aws_ebs_volume" "app_data" {
  availability_zone = "us-east-1a"
  size              = 8
  type              = "gp3"

  tags = {
    Name   = "Prod-App-Volume"
    Backup = "Daily"
  }
}

# 2. IAM Role allowing AWS DLM to manage EBS snapshots
resource "aws_iam_role" "dlm_lifecycle_role" {
  name = "dlm-ebs-lifecycle-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = join(".", ["dlm", "amazonaws", "com"])

        }
      }
    ]
  })
}

# Attach AWS's official managed DLM policy to the role
resource "aws_iam_role_policy_attachment" "dlm_lifecycle_policy" {
  role       = aws_iam_role.dlm_lifecycle_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSDataLifecycleManagerServiceRole"
}

# 3. AWS Data Lifecycle Manager (DLM) Policy for Automated Backups
resource "aws_dlm_lifecycle_policy" "daily_ebs_backup" {
  description        = "Daily automated EBS snapshot backup with 7-day retention"
  execution_role_arn = aws_iam_role.dlm_lifecycle_role.arn
  state              = "ENABLED"

  policy_details {
    resource_types = ["VOLUME"]

    target_tags = {
      Backup = "Daily"
    }

    schedule {
      name = "24-hour-backup-schedule"

      create_rule {
        interval      = 24
        interval_unit = "HOURS"
        times         = ["02:00"]
      }

      retain_rule {
        count = 7
      }

      tags_to_add = {
        SnapshotCreator = "DLM-Automated"
      }

      copy_tags = true
    }
  }
}

# Outputs to verify your resources quickly
output "ebs_volume_id" {
  value = aws_ebs_volume.app_data.id
}

output "dlm_policy_id" {
  value = aws_dlm_lifecycle_policy.daily_ebs_backup.id
}
