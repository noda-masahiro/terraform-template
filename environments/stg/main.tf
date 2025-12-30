# data Block
data "aws_subnet" "public" {
  for_each = toset(var.az)

  filter {
    name = "tag:Name"
    values = var.env == "prd" ? [
      format(
        "%s-%s-public-%s",
        var.env,
        local.project_name,
        each.value
      ),
      ] : [
      format(
        "stg-%s-public-%s",
        local.project_name,
        each.value
      ),
    ]
  }
}

data "aws_subnet" "protected" {
  for_each = toset(var.az)

  filter {
    name = "tag:Name"
    values = var.env == "prd" ? [
      format(
        "%s-%s-protected-%s",
        var.env,
        local.project_name,
        each.value
      ),
      ] : [
      format(
        "stg-%s-protected-%s",
        local.project_name,
        each.value
      ),
    ]
  }
}

data "aws_acm_certificate" "sub_domain" {
  tags = {
    Name = "cmn-project-sub-domain-acm"
  }
}

data "aws_route53_zone" "parent" {
  name = local.parent_domain
}

data "aws_acm_certificate" "cloudfront" {
  provider = aws.virginia
  tags = {
    Name = "cmn-project-cloudfront-acm"
  }
}

# VPC Resources
module "vpc" {
  source      = "../../modules/vpc"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags

  vpc_cidr_block    = var.vpc_cidr_block
  public_subnets    = var.public_subnets
  private_subnets   = var.private_subnets
  protected_subnets = var.protected_subnets

  flow_log_s3_bucket_arn = module.s3_vpc_flow_logs.arn
  region                 = var.aws_region

  vpc_endpoint_security_group_id     = module.security_groups.vpc_endpoint_security_group_id
  ses_vpc_endpoint_security_group_id = module.security_groups.ses_vpc_endpoint_security_group_id
}

# Route53 Resources
module "route53" {
  source = "../../modules/route53"

  env          = var.env
  environment  = var.env
  project_name = local.project_name
  owner        = "project" # 必要に応じて修正
  domain_name  = local.parent_domain

  zone_id       = data.aws_route53_zone.parent.zone_id
  parent_domain = local.parent_domain

  admin_host_name    = "admin"
  alb_admin_dns_name = module.alb_admin.dns_name
  alb_admin_zone_id  = module.alb_admin.zone_id

  user_host_name    = "user"
  alb_user_dns_name = module.alb_user.dns_name
  alb_user_zone_id  = module.alb_user.zone_id

  cdn_host_name          = var.cdn_host_name
  cloudfront_domain_name = module.cloudfront.domain_name
  cloudfront_zone_id     = module.cloudfront.zone_id

  a_records = [
    {
      name    = "stg1-admin"
      type    = "A"
      ttl     = 300
      records = []
      alias = {
        name                   = module.alb_admin.dns_name
        zone_id                = module.alb_admin.zone_id
        evaluate_target_health = true
      }
    },
    {
      name    = "stg1"
      type    = "A"
      ttl     = 300
      records = []
      alias = {
        name                   = module.alb_user.dns_name
        zone_id                = module.alb_user.zone_id
        evaluate_target_health = true
      }
    },
    {
      name    = "static-stg"
      type    = "A"
      ttl     = 300
      records = []
      alias = {
        name                   = module.cloudfront.domain_name
        zone_id                = module.cloudfront.zone_id
        evaluate_target_health = true
      }
    }
  ]
}

# Security Groups Resources
module "security_groups" {
  source      = "../../modules/security_group"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags

  vpc_id            = module.vpc.vpc_id
  vpc_cidr_block    = module.vpc.vpc_cidr_block
  aws_region        = var.aws_region
  s3_prefix_list_id = null # デフォルトのS3プレフィックスリストを使用
}

# IAM Resources
module "iam_ecs_task_execution_role" {
  source      = "../../modules/iam"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags

  roles = [
    {
      name               = "ecs-task-execution-role"
      assume_role_policy = file("${path.module}/../../modules/iam/assume_role_policy/ecs_task_execution_assume_role_policy.json")
      inline_policies = [
        {
          name   = "${local.name_prefix}-get-secrets-value-policy"
          policy = file("${path.module}/../../modules/iam/policy/get_secrets_value_policy.json")
        },
        {
          name   = "${local.name_prefix}-s3-access-policy"
          policy = file("${path.module}/../../modules/iam/policy/s3_access_policy.json")
        },
        {
          name   = "${local.name_prefix}-send-email-policy"
          policy = file("${path.module}/../../modules/iam/policy/send_email_policy.json")
        },
        {
          name   = "${local.name_prefix}-ssm-messages-policy"
          policy = file("${path.module}/../../modules/iam/policy/ssm_messages_policy.json")
        }
      ]
    }
  ]

  managed_policy_attachments = [
    {
      role       = "ecs-task-execution-role"
      policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
    }
  ]
}

module "iam_github_integration_role" {
  source      = "../../modules/iam"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags

  roles = [
    {
      name               = "github-integration-role"
      assume_role_policy = file("${path.module}/../../modules/iam/assume_role_policy/github_integration_assume_role_policy.json")
      inline_policies = [
        {
          name   = "${local.name_prefix}-ecr-push-policy"
          policy = file("${path.module}/../../modules/iam/policy/ecr_push_policy.json")
        }
      ]
    }
  ]
}

module "iam_postgresql_rds-monitoring_role" {
  source      = "../../modules/iam"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags

  roles = [
    {
      name               = "postgresql-rds-monitoring-role"
      assume_role_policy = file("${path.module}/../../modules/iam/assume_role_policy/postgresql_rds_monitoring_assume_role_policy.json")
      inline_policies = [
        {
          name   = "${local.name_prefix}-rds-enhanced-monitoring-policy"
          policy = templatefile("${path.module}/../../modules/iam/policy/rds_enhanced_monitoring_policy.json.tpl", { env = var.env })
        }
      ]
    }
  ]
}

module "iam_db_client_instance_role" {
  source      = "../../modules/iam"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags

  roles = [
    {
      name               = "db-client-instance-role"
      assume_role_policy = file("${path.module}/../../modules/iam/assume_role_policy/ec2_assume_role_policy.json")
    }
  ]

  custom_policies = [
    {
      name   = "ssm-agent-policy"
      policy = file("${path.module}/../../modules/iam/policy/ssm_agent_policy.json")
    }
  ]

  policy_attachments = [
    {
      role        = "db-client-instance-role"
      policy_name = "ssm-agent-policy"
    }
  ]

  managed_policy_attachments = [
    {
      role       = "db-client-instance-role"
      policy_arn = "arn:aws:iam::112233456789:policy/cmn-project-s3-access-policy"
    }
  ]
}

# CloudWatch Resources
module "cloudwatch" {
  source      = "../../modules/cloudwatch"
  name_prefix = local.name_prefix
  env         = var.env
  common_tags = local.common_tags
  tags = {
    Project = "project"
  }
  log_groups = [
    {
      name              = "/aws/ecs/${local.name_prefix}-admin-task"
      retention_in_days = 30
      tags              = { Name = "${local.name_prefix}-admin-task" }
    },
    {
      name              = "/aws/ecs/${local.name_prefix}-user-task"
      retention_in_days = 30
      tags              = { Name = "${local.name_prefix}-user-task" }
    },
    {
      name              = "/aws/ecs/containerinsights/${local.name_prefix}-cluster/performance"
      retention_in_days = 30
      tags              = { Name = "${local.name_prefix}-cluster-containerinsights" }
    },
    {
      name              = "/aws/rds/cluster/${local.name_prefix}-postgresql-db/postgresql"
      retention_in_days = 30
      tags              = { Name = "${local.name_prefix}-postgresql-rds" }
    },
    {
      name              = "/aws/rds/${local.name_prefix}-postgresql-rds/osmetrics"
      retention_in_days = 30
      tags              = { Name = "${local.name_prefix}-postgresql-rds-osmetrics" }
    },
    {
      name              = "aws-waf-logs-${local.name_prefix}-acl"
      retention_in_days = 30
      tags              = { Name = "aws-waf-logs-${local.name_prefix}-acl" }
    }
  ]
}

resource "aws_cloudwatch_log_resource_policy" "waf_log_policy" {
  policy_name = "${local.name_prefix}-webacl-policy"

  policy_document = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Service" : "delivery.logs.amazonaws.com"
        },
        Action = [
          "logs:PutLogEvents",
          "logs:CreateLogStream"
        ]
        "Resource" : "${module.cloudwatch.log_group_arns["aws-waf-logs-${local.name_prefix}-acl"]}:*"
        "Condition" : {
          "StringEquals" : {
            "aws:SourceAccount" : [
              "${local.aws_account_id}"
            ]
          }
        }
        "Condition" : {
          "StringEquals" : {
            "ArnLink" : [
              "arn:aws:logs:${var.aws_region}:${local.aws_account_id}:*"
            ]
          }
        }
      }
    ]
  })
}

# S3 Resources
module "s3_vpc_flow_logs" {
  source = "../../modules/s3"

  env                    = var.env
  name_prefix            = local.name_prefix
  bucket_name            = "vpc-flow-logs"
  enable_lifecycle_rules = true

  common_tags = local.common_tags
}

module "s3_backend" {
  source = "../../modules/s3"

  env                    = var.env
  name_prefix            = local.name_prefix
  bucket_name            = "backend"
  enable_lifecycle_rules = false

  common_tags = local.common_tags
}

resource "aws_s3_object" "images" {
  bucket = module.s3_backend.id
  key    = "images/"
}

resource "aws_s3_object" "videos" {
  bucket = module.s3_backend.id
  key    = "videos/"
}

resource "aws_s3_bucket_policy" "backend" {
  bucket = module.s3_backend.id
  policy = <<POLICY
{
    "Version": "2008-10-17",
    "Id": "PolicyForCloudFrontPrivateContent",
    "Statement": [
        {
            "Sid": "AllowCloudFrontServicePrincipal",
            "Effect": "Allow",
            "Principal": {
                "Service": "cloudfront.amazonaws.com"
            },
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::${module.s3_backend.id}/*",
            "Condition": {
                "StringEquals": {
                    "AWS:SourceArn": "arn:aws:cloudfront::${local.aws_account_id}:distribution/${module.cloudfront.cloudfront_distribution_id}"
                }
            }
        },
        {
            "Sid": "AllowECSAccess",
            "Effect": "Allow",
            "Principal": {
                "AWS": "${module.iam_ecs_task_execution_role.role_arns["ecs-task-execution-role"]}"
            },
            "Action": [
                "s3:PutObject",
                "s3:GetObject"
            ],
            "Resource": "arn:aws:s3:::${module.s3_backend.id}/*"
        }
    ]
}
POLICY
}

resource "aws_s3_bucket_cors_configuration" "backend" {
  bucket = module.s3_backend.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["POST", "GET", "HEAD", "PUT"]
    allowed_origins = ["*"]
    expose_headers  = []
    max_age_seconds = 0
  }
}

# CloudFront Resources
module "cloudfront" {
  source = "../../modules/cloudfront"

  env                            = var.env
  cdn_host_name                  = var.cdn_host_name
  route53_zone_name              = data.aws_route53_zone.parent.name
  s3_bucket_regional_domain_name = module.s3_backend.bucket_regional_domain_name
  s3_bucket_id                   = module.s3_backend.id
  acm_certificate_arn            = data.aws_acm_certificate.cloudfront.arn
  ordered_cache_behaviors = [
    {
      path_pattern           = "/images/*"
      allowed_methods        = ["GET", "HEAD"]
      cached_methods         = ["GET", "HEAD"]
      viewer_protocol_policy = "allow-all"
      cache_policy_id        = "dummy-value"
    },
    {
      path_pattern           = "/videos/*"
      allowed_methods        = ["GET", "HEAD"]
      cached_methods         = ["GET", "HEAD"]
      viewer_protocol_policy = "allow-all"
      cache_policy_id        = "dummy-value"
    }
  ]
  tags = local.common_tags
}

# ALB Resources
module "alb_admin" {
  source                = "../../modules/elb"
  name_prefix           = local.name_prefix
  env                   = var.env
  alb_name              = "admin"
  alb_internal          = false
  vpc_id                = module.vpc.vpc_id
  subnet_ids            = [for subnet in data.aws_subnet.public : subnet.id]
  security_group_ids    = [module.security_groups.admin_alb_security_group_id]
  acm_certificate_arn   = data.aws_acm_certificate.sub_domain.arn
  target_group_name     = "${local.name_prefix}-admin-tg"
  target_group_port     = 80
  target_group_protocol = "HTTP"
  target_type           = "ip"
  common_tags           = local.common_tags
}

module "alb_user" {
  source                = "../../modules/elb"
  name_prefix           = local.name_prefix
  env                   = var.env
  alb_name              = "user"
  alb_internal          = false
  vpc_id                = module.vpc.vpc_id
  subnet_ids            = [for subnet in data.aws_subnet.public : subnet.id]
  security_group_ids    = [module.security_groups.user_alb_security_group_id]
  acm_certificate_arn   = data.aws_acm_certificate.sub_domain.arn
  target_group_name     = "${local.name_prefix}-user-tg"
  target_group_port     = 80
  target_group_protocol = "HTTP"
  target_type           = "ip"
  common_tags           = local.common_tags
}

# ECS Resources
module "ecs" {
  source                              = "../../modules/ecs"
  env                                 = var.env
  name_prefix                         = local.name_prefix
  common_tags                         = local.common_tags
  aws_region                          = var.aws_region
  aws_account_id                      = local.aws_account_id
  external_task_definition_management = true
  tags = {
    Project = "project"
  }
  services = [
    {
      name                  = "admin"
      cpu                   = 1024
      memory                = 3072
      desired_count         = 1
      container_port        = 3000
      image                 = "${local.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/geniekinder-admin:latest"
      target_group_arn      = module.alb_admin.target_group_arn
      security_group_ids    = [module.security_groups.admin_ecs_security_group_id]
      subnet_ids            = [for subnet in data.aws_subnet.protected : subnet.id]
      execution_role_arn    = module.iam_ecs_task_execution_role.role_arns["ecs-task-execution-role"]
      task_role_arn         = module.iam_ecs_task_execution_role.role_arns["ecs-task-execution-role"]
      environment_variables = [] # 外部管理のため空
      secrets               = [] # 外部管理のため空
      log_group_name        = "/aws/ecs/${local.name_prefix}-admin-task"
      tags                  = { Service = "admin" }
    },
    {
      name                  = "user"
      cpu                   = 1024
      memory                = 3072
      desired_count         = 1
      container_port        = 3000
      image                 = "${local.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/geniekinder-user:latest"
      target_group_arn      = module.alb_user.target_group_arn
      security_group_ids    = [module.security_groups.user_ecs_security_group_id]
      subnet_ids            = [for subnet in data.aws_subnet.protected : subnet.id]
      execution_role_arn    = module.iam_ecs_task_execution_role.role_arns["ecs-task-execution-role"]
      task_role_arn         = module.iam_ecs_task_execution_role.role_arns["ecs-task-execution-role"]
      environment_variables = [] # 外部管理のため空
      secrets               = [] # 外部管理のため空
      log_group_name        = "/aws/ecs/${local.name_prefix}-user-task"
      tags                  = { Service = "user" }
    }
  ]
}

# ECR Resources
module "ecr" {
  source      = "../../modules/ecr"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags
  tags = {
    Project = "project"
  }
  repositories = [
    {
      name                 = "admin-ecr"
      image_tag_mutability = "MUTABLE"
      scan_on_push         = true
      encryption_type      = "AES256"
      tags                 = { Service = "admin" }
    },
    {
      name                 = "user-ecr"
      image_tag_mutability = "MUTABLE"
      scan_on_push         = true
      encryption_type      = "AES256"
      tags                 = { Service = "user" }
    }
  ]
}

# EC2 Resources
module "db_client_ec2" {
  source = "../../modules/ec2"

  env                            = var.env
  name_prefix                    = local.name_prefix
  instance_name                  = "db-client"
  ami_id                         = "ami-02e5504ea463e3f34"
  instance_type                  = "t3.micro"
  subnet_id                      = data.aws_subnet.protected[var.az[0]].id
  security_group_ids             = [module.security_groups.db_client_security_group_id]
  iam_instance_profile_name      = "${local.name_prefix}-db-client-instance"
  iam_instance_profile_role_name = module.iam_db_client_instance_role.role_names["db-client-instance-role"]
  root_volume_size               = 20
  root_volume_type               = "gp3"
  root_delete_on_termination     = true
  root_encrypted                 = true

  common_tags = local.common_tags
}

# RDS Resources
module "rds" {
  source      = "../../modules/rds"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags
  tags = {
    Project = "project"
  }
  cluster_identifier        = "${local.name_prefix}-postgresql-db"
  instance_identifier       = "${local.name_prefix}-postgresql-db-instance"
  engine                    = "aurora-postgresql"
  engine_version            = "16.6"
  database_name             = "project"
  master_username           = "project"
  master_password           = var.rds_master_password
  subnet_group_name         = module.vpc.database_subnet_group_name
  vpc_security_group_ids    = [module.security_groups.postgresql_security_group_id]
  kms_key_id                = var.rds_kms_key_id
  monitoring_role_arn       = module.iam_postgresql_rds-monitoring_role.role_arns["postgresql-rds-monitoring-role"]
  log_exports               = ["postgresql"]
  backup_retention_period   = 7
  deletion_protection       = true
  serverlessv2_min_capacity = 0.5
  serverlessv2_max_capacity = 4
  instance_class            = "db.serverless"
  db_parameter_group_name   = "default.aurora-postgresql16"
  cluster_parameters = [
    { name = "log_min_duration_statement", value = "5000" },
    { name = "log_min_messages", value = "error" },
    { name = "log_connections", value = "1" },
    { name = "log_disconnections", value = "1" },
    { name = "log_error_verbosity", value = "verbose" },
    { name = "timezone", value = "Asia/Tokyo" }
  ]
}

# WAF Resources
module "waf" {
  source      = "../../modules/waf"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags
  tags = {
    Project = "project"
  }
  rules = [
    {
      name                       = "AWSManagedRulesCommonRuleSet"
      priority                   = 100
      cloudwatch_metrics_enabled = true
      sampled_requests_enabled   = true
    },
    {
      name                       = "AWSManagedRulesKnownBadInputsRuleSet"
      priority                   = 300
      cloudwatch_metrics_enabled = true
      sampled_requests_enabled   = true
    },
    {
      name                       = "AWSManagedRulesSQLiRuleSet"
      priority                   = 400
      cloudwatch_metrics_enabled = true
      sampled_requests_enabled   = true
    },
    {
      name                       = "AWSManagedRulesLinuxRuleSet"
      priority                   = 500
      cloudwatch_metrics_enabled = true
      sampled_requests_enabled   = true
    }
  ]
  alb_arns = [
    module.alb_admin.alb_arn,
    module.alb_user.alb_arn
  ]
  log_group_arn = module.cloudwatch.log_group_arns["aws-waf-logs-${local.name_prefix}-acl"]
}

# SecretsManager Resources
module "secretsmanager" {
  source      = "../../modules/secretsmanager"
  env         = var.env
  name_prefix = local.name_prefix
  common_tags = local.common_tags
  tags = {
    Project = "project"
  }
  secrets = [
    {
      name        = "project-admin/app-info"
      tag_name    = "admin-app-info"
      description = "Admin application information"
    },
    {
      name        = "project-user/app-info"
      tag_name    = "user-app-info"
      description = "User application information"
    },
    {
      name        = "project/rds"
      tag_name    = "rds"
      description = "RDS database credentials"
    }
  ]
}
