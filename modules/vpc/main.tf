# VPC Module - Main Configuration

# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-vpc"
  })
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-igw"
  })
}

# Public Subnets
resource "aws_subnet" "public" {
  count             = length(var.public_subnets)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.public_subnets[count.index].cidr_block
  availability_zone = var.public_subnets[count.index].az

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-public-${var.public_subnets[count.index].az}"
    Type = "Public"
  })
}

# Private Subnets
resource "aws_subnet" "private" {
  count             = length(var.private_subnets)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnets[count.index].cidr_block
  availability_zone = var.private_subnets[count.index].az

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-private-${var.private_subnets[count.index].az}"
    Type = "Private"
  })
}

# Protected Subnets (for databases)
resource "aws_subnet" "protected" {
  count             = length(var.protected_subnets)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.protected_subnets[count.index].cidr_block
  availability_zone = var.protected_subnets[count.index].az

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-protected-${var.protected_subnets[count.index].az}"
    Type = "Protected"
  })
}

# Database Subnet Group
resource "aws_db_subnet_group" "private" {
  name       = "${var.name_prefix}-private"
  subnet_ids = aws_subnet.private[*].id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-private"
  })
}

# Elastic IP for NAT Gateway
resource "aws_eip" "nat" {
  count  = length(var.private_subnets)
  domain = "vpc"

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ngw-${var.public_subnets[count.index].az}"
  })

  depends_on = [aws_internet_gateway.main]
}

# NAT Gateway
resource "aws_nat_gateway" "main" {
  count         = length(var.private_subnets)
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${var.public_subnets[count.index].az}"
  })

  depends_on = [aws_internet_gateway.main]
}

# Public Route Table
resource "aws_route_table" "public" {
  count  = length(var.public_subnets)
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-public-rt-${var.public_subnets[count.index].az}"
  })
}

# Private Route Table
resource "aws_route_table" "private" {
  count  = length(var.private_subnets)
  vpc_id = aws_vpc.main.id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-private-rt-${var.private_subnets[count.index].az}"
  })
}

# Protected Route Table
resource "aws_route_table" "protected" {
  count  = length(var.protected_subnets)
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-protected-rt-${var.protected_subnets[count.index].az}"
  })
}

# Public Route Table Association
resource "aws_route_table_association" "public" {
  count          = length(var.public_subnets)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public[count.index].id
}

# Private Route Table Association
resource "aws_route_table_association" "private" {
  count          = length(var.private_subnets)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# Protected Route Table Association
resource "aws_route_table_association" "protected" {
  count          = length(var.protected_subnets)
  subnet_id      = aws_subnet.protected[count.index].id
  route_table_id = aws_route_table.protected[count.index].id
}

# VPC Flow Logs
resource "aws_flow_log" "main" {
  vpc_id = aws_vpc.main.id

  log_destination      = var.flow_log_s3_bucket_arn
  log_destination_type = "s3"

  traffic_type = "ALL"

  log_format = "$${version} $${account-id} $${interface-id} $${srcaddr} $${dstaddr} $${srcport} $${dstport} $${protocol} $${packets} $${bytes} $${start} $${end} $${action} $${log-status} $${pkt-srcaddr} $${pkt-dstaddr} $${tcp-flags} $${flow-direction} $${traffic-path}"

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-vpc-flow-log"
  })
}

# ---------------
# VPC Gateway Endpoint
# ---------------

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = concat(
    aws_route_table.public[*].id,
    aws_route_table.private[*].id,
    aws_route_table.protected[*].id
  )

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-s3-vpcendpoint"
  })

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "AllowAll",
        "Effect" : "Allow",
        "Principal" : "*",
        "Action" : "*",
        "Resource" : "*",
      }
    ]
  })
}

# ---------------
# VPC Interface Endpoint
# ---------------

# CloudWatch
resource "aws_vpc_endpoint" "cloudwatch" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.monitoring"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-cloudwatch-vpcendpoint"
  })
}

# CloudWatchLogs
resource "aws_vpc_endpoint" "cloudwatchlogs" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.logs"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-cloudwatchlogs-vpcendpoint"
  })
}

# SSM
resource "aws_vpc_endpoint" "ssm" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.ssm"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ssm-vpcendpoint"
  })
}

# SSMMessages
resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.ssmmessages"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ssmmessages-vpcendpoint"
  })
}

# SecretsManager
resource "aws_vpc_endpoint" "secretsmanager" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.secretsmanager"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-secretsmanager-vpcendpoint"
  })
}

# ECR API
resource "aws_vpc_endpoint" "ecrapi" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.ecr.api"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ecrapi-vpcendpoint"
  })
}

# ECR Docker
resource "aws_vpc_endpoint" "ecrdkr" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.ecr.dkr"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ecrdkr-vpcendpoint"
  })
}

# SES SMTP Interface
resource "aws_vpc_endpoint" "ses" {
  vpc_id            = aws_vpc.main.id
  subnet_ids        = [for s in aws_subnet.protected : s.id]
  service_name      = "com.amazonaws.${var.region}.email-smtp"
  vpc_endpoint_type = "Interface"

  security_group_ids = [var.ses_vpc_endpoint_security_group_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ses-vpcendpoint"
  })
}

