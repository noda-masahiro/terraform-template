# GuardDuty Module - Multi-region AWS GuardDuty setup
# This module accepts providers from the parent module

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

resource "aws_guardduty_detector" "guardduty" {
  enable = true
}
