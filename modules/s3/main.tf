# S3 Module - Main Configuration

# Main Bucket
resource "aws_s3_bucket" "main" {
  bucket        = "${var.name_prefix}-${var.bucket_name}"
  force_destroy = var.bucket_force_destroy

  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-${var.bucket_name}"
  })
}

# Bucket Versioning
resource "aws_s3_bucket_versioning" "main" {
  count = var.bucket_versioning ? 1 : 0

  bucket = aws_s3_bucket.main.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Bucket Server-Side Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  count = var.bucket_encryption ? 1 : 0

  bucket = aws_s3_bucket.main.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Bucket Public Access Block
resource "aws_s3_bucket_public_access_block" "main" {
  count = var.bucket_block_public_access ? 1 : 0

  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Bucket Lifecycle Rules
resource "aws_s3_bucket_lifecycle_configuration" "main" {
  count = var.enable_lifecycle_rules && length(var.bucket_lifecycle_rules) > 0 ? 1 : 0

  bucket = aws_s3_bucket.main.id

  # メインのライフサイクルルール
  dynamic "rule" {
    for_each = var.bucket_lifecycle_rules
    content {
      id     = rule.value.id
      status = rule.value.enabled ? "Enabled" : "Disabled"

      filter {
        prefix = rule.value.filter.prefix
      }

      dynamic "expiration" {
        for_each = rule.value.expiration != null ? [rule.value.expiration] : []
        content {
          days = expiration.value.days
        }
      }

      dynamic "noncurrent_version_expiration" {
        for_each = rule.value.noncurrent_version_expiration != null ? [rule.value.noncurrent_version_expiration] : []
        content {
          noncurrent_days = noncurrent_version_expiration.value.noncurrent_days
        }
      }
    }
  }

  # expired_object_delete_marker用の追加ルール
  dynamic "rule" {
    for_each = [for rule in var.bucket_lifecycle_rules : rule if rule.expired_object_delete_marker]
    content {
      id     = "${rule.value.id}-delete-markers"
      status = rule.value.enabled ? "Enabled" : "Disabled"

      filter {
        prefix = rule.value.filter.prefix
      }

      expiration {
        expired_object_delete_marker = true
      }
    }
  }
}
