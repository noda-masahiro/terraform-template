# Common Environment Locals
# This file contains local values that reference shared configuration
data "aws_caller_identity" "current" {}

locals {
  project_name = "project"
  name_prefix  = "${var.env}-${local.project_name}"

  # Common tags
  common_tags = merge(var.tags, {
    Env     = var.env
    Project = local.project_name
  })

  # AWS Account and Region info
  aws_account_id = data.aws_caller_identity.current.account_id

  # Timestamp for resource naming
  timestamp = formatdate("YYYYMMDD-hhmmss", timestamp())

  # Domain configuration
  parent_domain = "sample-${local.project_name}.jp"
  sub_domain    = "*.${local.parent_domain}"

}

