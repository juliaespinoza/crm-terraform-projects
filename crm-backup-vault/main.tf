data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
}

resource "aws_s3_bucket" "vault" {
  bucket = "${var.name}-${local.account_id}"
}

resource "aws_s3_bucket_public_access_block" "vault" {
  bucket                  = aws_s3_bucket.vault.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "vault" {
  bucket = aws_s3_bucket.vault.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "vault" {
  bucket = aws_s3_bucket.vault.id

  rule {
    bucket_key_enabled = true

    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.vault.arn
    }
  }
}

# Older copies get cheaper, then expire.
resource "aws_s3_bucket_lifecycle_configuration" "vault" {
  bucket = aws_s3_bucket.vault.id

  rule {
    id     = "age-out"
    status = "Enabled"
    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER_IR"
    }

    expiration {
      days = var.keep_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}

# One daily flow per Salesforce object, copying only what changed.
resource "aws_appflow_flow" "daily" {
  for_each = var.objects
  name     = "${var.name}-${lower(each.key)}"

  source_flow_config {
    connector_type         = "Salesforce"
    connector_profile_name = var.salesforce_connection

    source_connector_properties {
      salesforce {
        object                      = each.key
        enable_dynamic_field_update = true
        include_deleted_records     = true
      }
    }

    incremental_pull_config {
      datetime_type_field_name = "LastModifiedDate"
    }
  }

  destination_flow_config {
    connector_type = "S3"

    destination_connector_properties {
      s3 {
        bucket_name   = aws_s3_bucket.vault.bucket
        bucket_prefix = "salesforce"

        s3_output_format_config {
          file_type = "PARQUET"

          prefix_config {
            prefix_type   = "PATH"
            prefix_format = "DAY"
          }
        }
      }
    }
  }

  task {
    task_type     = "Map_all"
    source_fields = []

    connector_operator {
      salesforce = "NO_OP"
    }
  }

  trigger_config {
    trigger_type = "Scheduled"

    trigger_properties {
      scheduled {
        schedule_expression = "rate(1days)"
        data_pull_mode      = "Incremental"
      }
    }
  }

  depends_on = [aws_s3_bucket_policy.vault]
}
