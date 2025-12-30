resource "aws_alb" "main" {
  name                       = "${var.name_prefix}-${var.alb_name}-alb"
  internal                   = var.alb_internal
  load_balancer_type         = "application"
  subnets                    = var.subnet_ids
  security_groups            = var.security_group_ids
  enable_deletion_protection = false
  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-${var.alb_name}-alb"
  })
}

resource "aws_alb_target_group" "main" {
  name        = "${var.name_prefix}-${var.alb_name}-tg"
  port        = var.target_group_port
  protocol    = var.target_group_protocol
  vpc_id      = var.vpc_id
  target_type = var.target_type
  health_check {
    enabled             = var.health_check_enabled
    healthy_threshold   = var.health_check_healthy_threshold
    interval            = var.health_check_interval
    path                = var.health_check_path
    port                = var.health_check_port
    protocol            = var.health_check_protocol
    timeout             = var.health_check_timeout
    unhealthy_threshold = var.health_check_unhealthy_threshold
  }
  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-${var.alb_name}-tg"
  })
}

resource "aws_alb_listener" "main" {
  load_balancer_arn = aws_alb.main.id
  port              = var.listener_port
  protocol          = var.listener_protocol
  ssl_policy        = var.listener_ssl_policy
  certificate_arn   = var.acm_certificate_arn
  default_action {
    type = "forward"
    forward {
      target_group {
        arn    = aws_alb_target_group.main.id
        weight = 1
      }
      stickiness {
        enabled  = false
        duration = 1
      }
    }
  }
  tags = merge(var.common_tags, var.tags, {
    Name = "${var.name_prefix}-${var.alb_name}-alb-listener"
  })
}
