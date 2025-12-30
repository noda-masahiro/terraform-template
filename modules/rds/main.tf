resource "aws_rds_cluster_parameter_group" "main" {
  name   = "${var.env}-db-aurora-postgresql16"
  family = "aurora-postgresql16"

  dynamic "parameter" {
    for_each = var.cluster_parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = merge(var.common_tags, var.tags, {
    Name = "${var.env}-db-aurora-postgresql16"
  })
}

resource "aws_rds_cluster" "main" {
  cluster_identifier              = var.cluster_identifier
  engine                          = var.engine
  engine_version                  = var.engine_version
  storage_encrypted               = true
  backup_retention_period         = var.backup_retention_period
  preferred_backup_window         = "03:00-04:00"
  preferred_maintenance_window    = "mon:01:00-mon:02:00"
  port                            = 5432
  database_name                   = var.database_name
  master_username                 = var.master_username
  master_password                 = var.master_password
  deletion_protection             = var.deletion_protection
  db_subnet_group_name            = var.subnet_group_name
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.main.name
  vpc_security_group_ids          = var.vpc_security_group_ids
  copy_tags_to_snapshot           = true
  kms_key_id                      = var.kms_key_id
  performance_insights_enabled    = true
  enabled_cloudwatch_logs_exports = var.log_exports
  skip_final_snapshot             = true

  serverlessv2_scaling_configuration {
    min_capacity = var.serverlessv2_min_capacity
    max_capacity = var.serverlessv2_max_capacity
  }

  lifecycle {
    ignore_changes = [master_password]
  }

  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-postgresql-db-cluster"
  })
}

resource "aws_rds_cluster_instance" "main" {
  identifier              = var.instance_identifier
  cluster_identifier      = aws_rds_cluster.main.id
  instance_class          = var.instance_class
  engine                  = var.engine
  db_parameter_group_name = var.db_parameter_group_name
  monitoring_role_arn     = var.monitoring_role_arn
  monitoring_interval     = 60
  copy_tags_to_snapshot   = true
  ca_cert_identifier      = "rds-ca-rsa2048-g1"

  lifecycle {
    ignore_changes = [monitoring_interval]
  }

  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-db-instance"
  })
}
