# Security Group Module - Main Configuration

# Data source for S3 prefix list (default)
data "aws_prefix_list" "s3_default" {
  name = "com.amazonaws.${var.aws_region}.s3"
}

# ---------------
# VPC Endpoint Security Group
# ---------------

resource "aws_security_group" "vpc_endpoint" {
  count  = var.enable_vpc_endpoint_sg ? 1 : 0
  name   = "${var.name_prefix}-vpcendpoint-sg"
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-vpcendpoint-sg"
  })
}

resource "aws_security_group_rule" "vpc_endpoint_ingress" {
  count             = var.enable_vpc_endpoint_sg ? 1 : 0
  security_group_id = aws_security_group.vpc_endpoint[0].id

  type        = "ingress"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"
  cidr_blocks = [var.vpc_cidr_block]
  description = "Allow from vpc cidr"
}

resource "aws_security_group_rule" "vpc_endpoint_egress" {
  count             = var.enable_vpc_endpoint_sg ? 1 : 0
  security_group_id = aws_security_group.vpc_endpoint[0].id

  type        = "egress"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow to vpc cidr"
}

# ---------------
# SES VPC Endpoint Security Group
# ---------------

resource "aws_security_group" "ses_vpc_endpoint" {
  count  = var.enable_ses_vpc_endpoint_sg ? 1 : 0
  name   = "${var.name_prefix}-ses-vpcendpoint-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port   = 25
    to_port     = 25
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "Allow from vpc cidr"
  }

  ingress {
    from_port   = 465
    to_port     = 465
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "Allow from vpc cidr"
  }

  ingress {
    from_port   = 587
    to_port     = 587
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "Allow from vpc cidr"
  }

  ingress {
    from_port   = 2465
    to_port     = 2465
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "Allow from vpc cidr"
  }

  ingress {
    from_port   = 2587
    to_port     = 2587
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "Allow from vpc cidr"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow to vpc cidr"
  }

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-ses-vpcendpoint-sg"
  })
}

# ---------------
# DB Client Security Group
# ---------------

resource "aws_security_group" "db_client" {
  count  = var.enable_db_client_sg ? 1 : 0
  name   = "${var.name_prefix}-db-client-sg"
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-db-client-sg"
  })
}

resource "aws_security_group_rule" "dbclient_ingress_vpc_cidr_https" {
  count             = var.enable_db_client_sg ? 1 : 0
  security_group_id = aws_security_group.db_client[0].id

  type        = "ingress"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"
  cidr_blocks = [var.vpc_cidr_block]
  description = "Allow from vpc cidr"
}

resource "aws_security_group_rule" "dbclient_egress_vpc_cidr_https" {
  count             = var.enable_db_client_sg ? 1 : 0
  security_group_id = aws_security_group.db_client[0].id

  type        = "egress"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"
  cidr_blocks = [var.vpc_cidr_block]
  description = "Allow to vpc cidr"
}

resource "aws_security_group_rule" "dbclient_egress_vpc_cidr_postgresql" {
  count             = var.enable_db_client_sg ? 1 : 0
  security_group_id = aws_security_group.db_client[0].id

  type        = "egress"
  from_port   = 5432
  to_port     = 5432
  protocol    = "tcp"
  cidr_blocks = [var.vpc_cidr_block]
  description = "Allow postgresql connection to vpc cidr"
}

resource "aws_security_group_rule" "dbclient_egress_s3_prefix_list" {
  count             = var.enable_db_client_sg ? 1 : 0
  security_group_id = aws_security_group.db_client[0].id

  type            = "egress"
  from_port       = 443
  to_port         = 443
  protocol        = "tcp"
  prefix_list_ids = [data.aws_prefix_list.s3_default.id]
  description     = "Allow https connection to s3_prefix_list"
}

# ---------------
# PostgreSQL RDS Security Group
# ---------------

resource "aws_security_group" "postgresql" {
  count  = var.enable_postgresql_sg ? 1 : 0
  name   = "${var.name_prefix}-postgresql-rds-sg"
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-postgresql-rds-sg"
  })
}

resource "aws_security_group_rule" "postgresql_rds_ingress" {
  count             = var.enable_postgresql_sg ? 1 : 0
  security_group_id = aws_security_group.postgresql[0].id

  type        = "ingress"
  from_port   = 5432
  to_port     = 5432
  protocol    = "tcp"
  cidr_blocks = [var.vpc_cidr_block]
  description = "Allow postgresql connection from vpc cidr"
}

resource "aws_security_group_rule" "postgresql_rds_egress" {
  count             = var.enable_postgresql_sg ? 1 : 0
  security_group_id = aws_security_group.postgresql[0].id

  type        = "egress"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow to vpc cidr"
}

# ---------------
# Admin ALB Security Group
# ---------------

resource "aws_security_group" "admin_alb" {
  count  = var.enable_admin_alb_sg ? 1 : 0
  name   = "${var.name_prefix}-admin-alb-sg"
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-admin-alb-sg"
  })
}

resource "aws_security_group_rule" "admin_alb_ingress" {
  count             = var.enable_admin_alb_sg ? 1 : 0
  security_group_id = aws_security_group.admin_alb[0].id

  type        = "ingress"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow from internet"
}

resource "aws_security_group_rule" "admin_alb_egress" {
  count             = var.enable_admin_alb_sg ? 1 : 0
  security_group_id = aws_security_group.admin_alb[0].id

  type        = "egress"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow to anywhere"
}

# ---------------
# User ALB Security Group
# ---------------

resource "aws_security_group" "user_alb" {
  count  = var.enable_user_alb_sg ? 1 : 0
  name   = "${var.name_prefix}-user-alb-sg"
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-user-alb-sg"
  })
}

resource "aws_security_group_rule" "user_alb_ingress" {
  count             = var.enable_user_alb_sg ? 1 : 0
  security_group_id = aws_security_group.user_alb[0].id

  type        = "ingress"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow from internet"
}

resource "aws_security_group_rule" "user_alb_egress" {
  count             = var.enable_user_alb_sg ? 1 : 0
  security_group_id = aws_security_group.user_alb[0].id

  type        = "egress"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow to anywhere"
}

# ---------------
# Admin ECS Security Group
# ---------------

resource "aws_security_group" "admin_ecs" {
  count  = var.enable_admin_ecs_sg ? 1 : 0
  name   = "${var.name_prefix}-admin-ecs-sg"
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-admin-ecs-sg"
  })
}

resource "aws_security_group_rule" "admin_ecs_ingress" {
  count             = var.enable_admin_ecs_sg ? 1 : 0
  security_group_id = aws_security_group.admin_ecs[0].id

  type                     = "ingress"
  from_port                = 3000
  to_port                  = 3000
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.admin_alb[0].id
  description              = "Allow from admin ALB"
}

resource "aws_security_group_rule" "admin_ecs_egress" {
  count             = var.enable_admin_ecs_sg ? 1 : 0
  security_group_id = aws_security_group.admin_ecs[0].id

  type        = "egress"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow to anywhere"
}

# ---------------
# User ECS Security Group
# ---------------

resource "aws_security_group" "user_ecs" {
  count  = var.enable_user_ecs_sg ? 1 : 0
  name   = "${var.name_prefix}-user-ecs-sg"
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-user-ecs-sg"
  })
}

resource "aws_security_group_rule" "user_ecs_ingress" {
  count             = var.enable_user_ecs_sg ? 1 : 0
  security_group_id = aws_security_group.user_ecs[0].id

  type                     = "ingress"
  from_port                = 3000
  to_port                  = 3000
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.user_alb[0].id
  description              = "Allow from user ALB"
}

resource "aws_security_group_rule" "user_ecs_egress" {
  count             = var.enable_user_ecs_sg ? 1 : 0
  security_group_id = aws_security_group.user_ecs[0].id

  type        = "egress"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
  description = "Allow to anywhere"
}
