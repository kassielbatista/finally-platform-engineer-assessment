/**
 * Service Module - Main Resources
 * 
 * This module provisions core infrastructure components for a containerized microservice
 * including IAM roles, security groups, CloudWatch log groups, and ECS task definitions.
 */

# CloudWatch Log Group for application logs
resource "aws_cloudwatch_log_group" "service" {
  name              = "/ecs/${var.service_name}"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name        = "${var.service_name}-logs"
      Service     = var.service_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  )
}

# IAM Role for ECS Task Execution (used by ECS agent to pull images, write logs)
resource "aws_iam_role" "task_execution" {
  name               = "${var.service_name}-task-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_execution_assume_role.json

  tags = merge(
    var.tags,
    {
      Name        = "${var.service_name}-task-execution-role"
      Service     = var.service_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  )
}

data "aws_iam_policy_document" "ecs_task_execution_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# Attach AWS managed policy for ECS task execution (pulls images from ECR, writes logs)
resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# IAM Role for ECS Task (used by the container application itself)
resource "aws_iam_role" "task" {
  name               = "${var.service_name}-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume_role.json

  tags = merge(
    var.tags,
    {
      Name        = "${var.service_name}-task-role"
      Service     = var.service_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  )
}

data "aws_iam_policy_document" "ecs_task_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# Least-privilege IAM policy for the task
resource "aws_iam_role_policy" "task" {
  name   = "${var.service_name}-task-policy"
  role   = aws_iam_role.task.id
  policy = data.aws_iam_policy_document.task.json
}

data "aws_iam_policy_document" "task" {
  # Allow writing logs to the service's CloudWatch Log Group
  statement {
    sid    = "AllowCloudWatchLogs"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = [
      "${aws_cloudwatch_log_group.service.arn}:*"
    ]
  }

  # Allow reading from specified S3 buckets (least-privilege)
  dynamic "statement" {
    for_each = length(var.s3_read_buckets) > 0 ? [1] : []

    content {
      sid    = "AllowS3Read"
      effect = "Allow"

      actions = [
        "s3:GetObject",
        "s3:GetObjectVersion",
        "s3:ListBucket"
      ]

      resources = flatten([
        for bucket in var.s3_read_buckets : [
          "arn:aws:s3:::${bucket}",
          "arn:aws:s3:::${bucket}/*"
        ]
      ])
    }
  }

  # Allow writing to specified S3 buckets (if needed)
  dynamic "statement" {
    for_each = length(var.s3_write_buckets) > 0 ? [1] : []

    content {
      sid    = "AllowS3Write"
      effect = "Allow"

      actions = [
        "s3:PutObject",
        "s3:PutObjectAcl",
        "s3:DeleteObject"
      ]

      resources = flatten([
        for bucket in var.s3_write_buckets : [
          "arn:aws:s3:::${bucket}/*"
        ]
      ])
    }
  }

  # Additional custom IAM policy statements (extensible for future needs)
  dynamic "statement" {
    for_each = var.additional_iam_policy_statements

    content {
      sid       = statement.value.sid
      effect    = statement.value.effect
      actions   = statement.value.actions
      resources = statement.value.resources
    }
  }
}

# Security Group for the service
resource "aws_security_group" "service" {
  name        = "${var.service_name}-sg"
  description = "Security group for ${var.service_name}"
  vpc_id      = var.vpc_id

  tags = merge(
    var.tags,
    {
      Name        = "${var.service_name}-sg"
      Service     = var.service_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  )
}

# Ingress rule: Allow traffic only from load balancer
resource "aws_security_group_rule" "ingress_from_alb" {
  type                     = "ingress"
  from_port                = var.container_port
  to_port                  = var.container_port
  protocol                 = "tcp"
  source_security_group_id = var.alb_security_group_id
  security_group_id        = aws_security_group.service.id
  description              = "Allow inbound traffic from load balancer"
}

# Egress rule: Allow all outbound traffic (for external API calls, package downloads, etc.)
resource "aws_security_group_rule" "egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.service.id
  description       = "Allow all outbound traffic"
}

# ECS Task Definition
resource "aws_ecs_task_definition" "service" {
  family                   = var.service_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = var.service_name
      image     = var.docker_image_uri
      essential = true

      portMappings = [
        {
          containerPort = var.container_port
          protocol      = "tcp"
        }
      ]

      environment = [
        for key, value in var.environment_variables : {
          name  = key
          value = value
        }
      ]

      secrets = [
        for key, value in var.secrets : {
          name      = key
          valueFrom = value
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.service.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }

      healthCheck = var.health_check_enabled ? {
        command     = var.health_check_command
        interval    = var.health_check_interval
        timeout     = var.health_check_timeout
        retries     = var.health_check_retries
        startPeriod = var.health_check_start_period
      } : null
    }
  ])

  tags = merge(
    var.tags,
    {
      Name        = "${var.service_name}-task-definition"
      Service     = var.service_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  )
}

