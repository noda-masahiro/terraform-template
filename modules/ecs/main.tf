# ECS Module - Main Configuration

# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "${var.name_prefix}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = merge(var.common_tags, var.tags, {
    Name                                 = "${var.name_prefix}-cluster"
    "AWS.SSM.AppManager.ECS.Cluster.ARN" = "arn:aws:ecs:${var.aws_region}:${var.aws_account_id}:cluster/${var.name_prefix}-cluster"
  })

  lifecycle {
    ignore_changes = [
      tags,
      tags_all
    ]
  }
}

# ECS Task Definitions - 外部管理の場合
resource "aws_ecs_task_definition" "main_external" {
  for_each = var.external_task_definition_management ? { for service in var.services : service.name => service } : {}

  family             = "${var.name_prefix}-${each.value.name}-task"
  cpu                = each.value.cpu
  memory             = each.value.memory
  execution_role_arn = each.value.execution_role_arn
  task_role_arn      = each.value.task_role_arn
  network_mode       = "awsvpc"
  requires_compatibilities = [
    "FARGATE",
  ]
  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  # 外部管理の場合はダミーのコンテナ定義
  container_definitions = jsonencode([
    {
      name      = "${var.name_prefix}-${each.value.name}"
      image     = "amazon/amazon-ecs-sample:latest" # ダミーイメージ
      essential = true
      portMappings = [
        {
          containerPort = each.value.container_port
          hostPort      = each.value.container_port
          protocol      = "tcp"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = each.value.log_group_name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "ecs"
        }
      }
    },
  ])

  tags = merge(var.common_tags, var.tags, each.value.tags, {
    Name = "${var.name_prefix}-${each.value.name}-task"
  })

  lifecycle {
    ignore_changes = [
      container_definitions,
      cpu,
      memory,
      execution_role_arn,
      task_role_arn,
      requires_compatibilities,
      runtime_platform,
      family
    ]
  }
}

# ECS Task Definitions - 内部管理の場合
resource "aws_ecs_task_definition" "main_internal" {
  for_each = var.external_task_definition_management ? {} : { for service in var.services : service.name => service }

  family             = "${var.name_prefix}-${each.value.name}-task"
  cpu                = each.value.cpu
  memory             = each.value.memory
  execution_role_arn = each.value.execution_role_arn
  task_role_arn      = each.value.task_role_arn
  network_mode       = "awsvpc"
  requires_compatibilities = [
    "FARGATE",
  ]
  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  # 内部管理の場合は通常のコンテナ定義
  container_definitions = jsonencode([
    {
      name  = "${var.name_prefix}-${each.value.name}"
      image = each.value.image

      essential = true
      portMappings = [
        {
          containerPort = each.value.container_port
          hostPort      = each.value.container_port
          protocol      = "tcp"
        }
      ]
      environment = each.value.environment_variables
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = each.value.log_group_name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "ecs"
        }
      }
      secrets = each.value.secrets
    },
  ])

  tags = merge(var.common_tags, var.tags, each.value.tags, {
    Name = "${var.name_prefix}-${each.value.name}-task"
  })
}

# ECS Services
resource "aws_ecs_service" "main" {
  for_each = { for service in var.services : service.name => service }

  name                    = "${var.name_prefix}-${each.value.name}-service"
  cluster                 = aws_ecs_cluster.main.id
  task_definition         = var.external_task_definition_management ? aws_ecs_task_definition.main_external[each.value.name].arn : aws_ecs_task_definition.main_internal[each.value.name].arn
  desired_count           = each.value.desired_count
  enable_ecs_managed_tags = true
  enable_execute_command  = true
  launch_type             = "FARGATE"

  load_balancer {
    target_group_arn = each.value.target_group_arn
    container_name   = "${var.name_prefix}-${each.value.name}"
    container_port   = each.value.container_port
  }

  network_configuration {
    security_groups = each.value.security_group_ids
    subnets         = each.value.subnet_ids
  }

  tags = merge(var.common_tags, var.tags, each.value.tags, {
    Name = "${var.name_prefix}-${each.value.name}-service"
  })

  lifecycle {
    ignore_changes = [
      task_definition
    ]
  }
}
