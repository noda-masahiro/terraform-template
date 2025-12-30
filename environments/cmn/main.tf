# Common Environment (cmn) - Main Configuration
# This environment contains shared resources used across all environments

# Route53 Resources
# Parent DNS Zone - Management Console で Route53 Register により作成したゾーンを terraform import し作成する。
resource "aws_route53_zone" "parent" {
  name = local.parent_domain

  comment = "Public Domain for sample-project by Route53 Register. Imported by Terraform."

  tags = local.common_tags
}

module "route53" {
  source = "../../modules/route53"

  env          = var.env
  environment  = var.env
  project_name = local.project_name
  owner        = "project" # 必要に応じて修正
  domain_name  = local.parent_domain

  zone_id       = aws_route53_zone.parent.zone_id
  parent_domain = local.parent_domain

  admin_host_name = "admin"
  user_host_name  = "user"

  cname_records = [
    {
      name   = "dummy-value._domainkey"
      ttl    = 300
      record = "dummy-value.dkim.amazonses.com"
    },
    {
      name   = "dummy-value._domainkey"
      ttl    = 300
      record = "dummy-value.dkim.amazonses.com"
    },
    {
      name   = "dummy-value._domainkey"
      ttl    = 300
      record = "dummy-value.dkim.amazonses.com"
    },
    {
      name   = "dummy-value"
      ttl    = 300
      record = "dummy-value.zfyfvmchrl.acm-validations.aws."
    }
  ]

  mx_records = [
    {
      name = ""
      ttl  = 300
      records = [
        "10\tmx3.siriuscloud.jp"
      ]
    }
  ]

  txt_records = [
    {
      name = ""
      ttl  = 300
      records = [
        "v=spf1 include:ispspf.siriuscloud.jp include:amazonses.com include:mdtomato.maildealer.jp ~all",
        "google-site-verification=dummy-value"
      ]
    },
    {
      name = "_dmarc"
      ttl  = 300
      records = [
        "v=DMARC1; p=none; sp=none adkim=r; aspf=r; fo=1; rua=mailto:dmarc-aggregat@sample-project.jp; ruf=mailto:dmarc-forensic@sample-project.jp"
      ]
    },
    {
      name = "sci17413._domainkey"
      ttl  = 300
      records = [
        "v=DKIM1; k=rsa; p=dummy-value"
      ]
    }
  ]

  ns_records = [
    {
      name = ""
      ttl  = 172800
      records = [
        "ns-1643.awsdns-13.co.uk.",
        "ns-165.awsdns-20.com.",
        "ns-1086.awsdns-07.org.",
        "ns-947.awsdns-54.net."
      ]
    }
  ]
}

# ACM for parent domain (ap-northeast-1)
resource "aws_acm_certificate" "parent_domain" {
  domain_name       = local.parent_domain
  validation_method = "DNS"

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-parent-domain-acm"
  })
}

# ACM for subdomain (ap-northeast-1)
resource "aws_acm_certificate" "sub_domain" {
  domain_name       = local.sub_domain
  validation_method = "DNS"

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-sub-domain-acm"
  })
}

# ACM for CloudFront (us-east-1)
resource "aws_acm_certificate" "cdn" {
  provider          = aws.virginia
  domain_name       = local.sub_domain
  validation_method = "DNS"

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-cloudfront-acm"
  })
}

# ACM validation records
resource "aws_route53_record" "acm_validation" {
  zone_id = aws_route53_zone.parent.id
  name    = "dummy-value.${local.parent_domain}"
  records = ["dummy-value.zfyfvmchrl.acm-validations.aws."]
  type    = "CNAME"
  ttl     = 300
}

# ACM certificate validations
resource "aws_acm_certificate_validation" "parent_domain" {
  certificate_arn         = aws_acm_certificate.parent_domain.arn
  validation_record_fqdns = [aws_route53_record.acm_validation.fqdn]
}

resource "aws_acm_certificate_validation" "sub_domain" {
  certificate_arn         = aws_acm_certificate.sub_domain.arn
  validation_record_fqdns = [aws_route53_record.acm_validation.fqdn]
}

resource "aws_acm_certificate_validation" "cdn" {
  provider                = aws.virginia
  certificate_arn         = aws_acm_certificate.cdn.arn
  validation_record_fqdns = [aws_route53_record.acm_validation.fqdn]
}

# IAM Resources
## IAM Role

# ---------------
# CloudTrail
# ---------------

resource "aws_iam_role" "cloudtrail" {
  name = "${local.name_prefix}-cloudtrail-role"

  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Principal" : {
          "Service" : "cloudtrail.amazonaws.com"
        },
        "Action" : "sts:AssumeRole"
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-cloudtrail-role"
    },
  )
}

# ---------------
# Config
# ---------------

resource "aws_iam_role" "config" {
  name = "${local.name_prefix}-config-role"

  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "config.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": "",
      "Condition": {
        "StringEquals": {
          "AWS:SourceAccount": "${local.aws_account_id}"
        }
      }
    }
  ]
}
POLICY

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-config-role"
    },
  )
}

# IAM Policy

//Config Policy 
resource "aws_iam_role_policy_attachment" "config" {
  role       = aws_iam_role.config.name
  policy_arn = data.aws_iam_policy.config.arn
}

# 公式管理ポリシーを利用
data "aws_iam_policy" "config" {
  name = "AWS_ConfigRole"
}

//S3 Access Policy
resource "aws_iam_policy" "s3_access" {
  name        = "${local.name_prefix}-s3-access-policy"
  description = "S3 Full Access Policy"

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : [
          "s3:*"
        ],
        "Resource" : "*"
      }
    ]
  })
}

//CloudWatch PutMetricData Policy
resource "aws_iam_policy" "cloudwatch" {
  name        = "${local.name_prefix}-cloudwatch-put-metric-policy"
  description = "CloudWatch PutMetricData Policy"

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : [
          "cloudwatch:PutMetricData"
        ],
        "Resource" : "*"
      }
    ]
  })
}

//Cloudtrail CloudWatchLogs Policy 
resource "aws_iam_role_policy" "cloudtrail_cloudwatch_logs" {
  name = "${local.name_prefix}-cloudtrail-cloudwatch-logs-policy"
  role = aws_iam_role.cloudtrail.id

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "AllowAccessToCloudWatchLogs",
        "Effect" : "Allow",
        "Action" : [
          "logs:*",
        ],
        "Resource" : [
          "${aws_cloudwatch_log_group.cloudtrail.arn}",
          "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
        ]
      }
    ]
  })
}

## IAM User

resource "aws_iam_user" "ses" {
  name = "${local.name_prefix}-ses-user"
}

# CloudTrail Resources

resource "aws_cloudtrail" "cloudtrail" {
  name                          = "${local.name_prefix}-cloudtrail"
  s3_bucket_name                = module.s3_cloudtrail_logs.bucket_name
  s3_key_prefix                 = ""
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true
  enable_log_file_validation    = true
  cloud_watch_logs_group_arn    = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
  cloud_watch_logs_role_arn     = aws_iam_role.cloudtrail.arn

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-cloudtrail"
    },
  )

  depends_on = [
    module.s3_cloudtrail_logs,
    aws_cloudwatch_log_group.cloudtrail
  ]
}

# CloudWatch Resources

resource "aws_cloudwatch_log_group" "cloudtrail" {
  name              = "/aws/cloudtrail"
  retention_in_days = 30

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-cloudtrail"
    },
  )

}

# SessionManager Resources

# -- SSM Log 設定 -- #
# terraform apply 前に下記手順を実施する。
# https://qiita.com/momin/items/964e62d7658f5d1ac223
#1. aws ssm get-document --name SSM-SessionManagerRunShell
#2. aws ssm delete-document --name SSM-SessionManagerRunShell
#3. aws ssm get-document --name SSM-SessionManagerRunShell
resource "aws_ssm_document" "session-manager-settings" {
  name            = "SSM-SessionManagerRunShell"
  document_type   = "Session"
  document_format = "JSON"

  content = <<DOC
{
    "schemaVersion": "1.0",
    "description": "Document to hold regional settings for Session Manager",
    "sessionType": "Standard_Stream",
    "inputs": {
        "s3BucketName": "${module.s3_ssm_agent_logs.bucket_name}",
        "s3EncryptionEnabled": true
    }
}
DOC
}

# S3 Resources

module "s3_cloudtrail_logs" {
  source = "../../modules/s3"

  env                    = var.env
  name_prefix            = local.name_prefix
  bucket_name            = "cloudtrail-logs"
  enable_lifecycle_rules = true

  common_tags = local.common_tags
}

module "s3_ssm_agent_logs" {
  source = "../../modules/s3"

  env                    = var.env
  name_prefix            = local.name_prefix
  bucket_name            = "ssm-agent-logs"
  enable_lifecycle_rules = true

  common_tags = local.common_tags
}

module "s3_config_logs" {
  source = "../../modules/s3"

  env                    = var.env
  name_prefix            = local.name_prefix
  bucket_name            = "config"
  enable_lifecycle_rules = true

  common_tags = local.common_tags
}

# Config Resources

module "config_ap-northeast-1" {
  source = "../../modules/config/"

  is_main_region        = true
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.ap-northeast-1
  }
}

module "config_ap-northeast-3" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.ap-northeast-3
  }
}

module "config_us-east-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.us-east-1
  }
}

module "config_us-east-2" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.us-east-2
  }
}

module "config_us-west-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.us-west-1
  }
}

module "config_us-west-2" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.us-west-2
  }
}

module "config_ap-south-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.ap-south-1
  }
}

module "config_ap-northeast-2" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.ap-northeast-2
  }
}

module "config_ap-southeast-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.ap-southeast-1
  }
}

module "config_ap-southeast-2" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.ap-southeast-2
  }
}

module "config_ca-central-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.ca-central-1
  }
}

module "config_eu-central-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.eu-central-1
  }
}

module "config_eu-west-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.eu-west-1
  }
}

module "config_eu-west-2" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.eu-west-2
  }
}

module "config_eu-west-3" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.eu-west-3
  }
}

module "config_eu-north-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.eu-north-1
  }
}

module "config_sa-east-1" {
  source = "../../modules/config/"

  is_main_region        = false
  env                   = var.env
  name_prefix           = local.name_prefix
  config_role_arn       = aws_iam_role.config.arn
  config_s3_bucket_name = module.s3_config_logs.bucket_name

  providers = {
    aws = aws.sa-east-1
  }
}

# GuardDuty Resources

module "guardduty_ap-northeast-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.ap-northeast-1
  }
}

module "guardduty_ap-northeast-3" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.ap-northeast-3
  }
}

module "guardduty_us-east-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.us-east-1
  }
}

module "guardduty_us-east-2" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.us-east-2
  }
}

module "guardduty_us-west-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.us-west-1
  }
}

module "guardduty_us-west-2" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.us-west-2
  }
}

module "guardduty_ap-south-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.ap-south-1
  }
}

module "guardduty_ap-northeast-2" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.ap-northeast-2
  }
}

module "guardduty_ap-southeast-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.ap-southeast-1
  }
}

module "guardduty_ap-southeast-2" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.ap-southeast-2
  }
}

module "guardduty_ca-central-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.ca-central-1
  }
}

module "guardduty_eu-central-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.eu-central-1
  }
}

module "guardduty_eu-west-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.eu-west-1
  }
}

module "guardduty_eu-west-2" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.eu-west-2
  }
}

module "guardduty_eu-west-3" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.eu-west-3
  }
}

module "guardduty_eu-north-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.eu-north-1
  }
}

module "guardduty_sa-east-1" {
  source = "../../modules/guardduty/"

  providers = {
    aws = aws.sa-east-1
  }
}

# SecretsManager Resources

resource "aws_secretsmanager_secret" "ses_user" {
  name        = "${local.name_prefix}-ses-user"
  description = "SecretsManager for SES user"

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ses-user"
  })
}

# Security Hub Resources
resource "aws_securityhub_account" "main" {}

