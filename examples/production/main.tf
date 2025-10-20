/**
 * Production Environment - AI Service Deployment
 * 
 * This example demonstrates how a product team would deploy the AI service
 * to a production environment with production-grade configurations.
 */

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Production should ALWAYS use remote state backend
  # backend "s3" {
  #   bucket         = "finally-terraform-state"
  #   key            = "ai-service/production/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "production"
      ManagedBy   = "terraform"
      Team        = "ai-platform"
      Project     = "financial-advisory"
      CostCenter  = "engineering"
      Compliance  = "SOC2"
    }
  }
}

# Data sources for existing infrastructure
data "aws_vpc" "main" {
  id = var.vpc_id
}

data "aws_security_group" "alb" {
  id = var.alb_security_group_id
}

# Deploy the AI service using the reusable module
module "ai_service" {
  source = "../../modules/service"

  # Service identification
  service_name = "ai-service-production"
  environment  = "production"

  # Networking
  vpc_id                = data.aws_vpc.main.id
  alb_security_group_id = data.aws_security_group.alb.id
  container_port        = 8080

  # Container image - should use specific version tags in production
  docker_image_uri = var.docker_image_uri
  aws_region       = var.aws_region

  # Compute resources (higher for production)
  cpu    = 1024 # 1 vCPU
  memory = 2048 # 2 GB

  # IAM permissions - least privilege
  s3_read_buckets = [
    "finally-ai-models-production"
  ]

  # Optional: Additional S3 write access if needed
  # s3_write_buckets = [
  #   "finally-ai-outputs-production"
  # ]

  # Optional: Additional IAM policies for production needs
  # additional_iam_policy_statements = [
  #   {
  #     sid    = "AllowKMSDecrypt"
  #     effect = "Allow"
  #     actions = [
  #       "kms:Decrypt",
  #       "kms:DescribeKey"
  #     ]
  #     resources = [
  #       "arn:aws:kms:us-east-1:123456789012:key/production-key-id"
  #     ]
  #   }
  # ]

  # Logging configuration - longer retention for compliance
  log_retention_days = 90 # SOC 2 compliance typically requires 90+ days

  # Application configuration
  environment_variables = {
    ENVIRONMENT     = "production"
    LOG_LEVEL       = "info" # Less verbose in production
    API_VERSION     = "v1"
    FEATURE_FLAGS   = "stable_features_only"
    MODEL_BUCKET    = "finally-ai-models-production"
    MAX_REQUESTS    = "1000"
    TIMEOUT_SECONDS = "30"
    ENABLE_METRICS  = "true"
    DATADOG_ENABLED = "true"
  }

  # Secrets (ARNs from AWS Secrets Manager)
  secrets = {
    DATABASE_URL    = var.database_url_secret_arn
    API_KEY         = var.api_key_secret_arn
    ENCRYPTION_KEY  = var.encryption_key_secret_arn
    DATADOG_API_KEY = var.datadog_api_key_secret_arn
  }

  # Health check configuration - more aggressive in production
  health_check_enabled      = true
  health_check_command      = ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"]
  health_check_interval     = 30
  health_check_timeout      = 5
  health_check_retries      = 3
  health_check_start_period = 90 # More time for production startup

  # Additional tags for production
  tags = {
    Owner              = "platform-team"
    Description        = "AI-powered financial advisory service - Production"
    DataClassification = "Confidential"
    BackupRequired     = "true"
  }
}

# Optional: Create ECS Service with production-grade configuration
# resource "aws_ecs_service" "ai_service" {
#   name            = "ai-service-production"
#   cluster         = var.ecs_cluster_id
#   task_definition = module.ai_service.task_definition_arn
#   desired_count   = 3 # Higher count for production availability
#   launch_type     = "FARGATE"
#   
#   # Enable deployment circuit breaker for safe deployments
#   deployment_circuit_breaker {
#     enable   = true
#     rollback = true
#   }
#
#   deployment_configuration {
#     minimum_healthy_percent = 100
#     maximum_percent         = 200
#   }
#
#   network_configuration {
#     subnets          = var.private_subnet_ids
#     security_groups  = [module.ai_service.security_group_id]
#     assign_public_ip = false
#   }
#
#   load_balancer {
#     target_group_arn = var.target_group_arn
#     container_name   = "ai-service-production"
#     container_port   = 8080
#   }
#
#   # Enable service discovery if using AWS Cloud Map
#   # service_registries {
#   #   registry_arn = aws_service_discovery_service.ai_service.arn
#   # }
#
#   # Lifecycle settings
#   lifecycle {
#     ignore_changes = [desired_count] # Allow auto-scaling to manage count
#   }
# }

# Optional: Auto-scaling configuration for production
# resource "aws_appautoscaling_target" "ai_service" {
#   max_capacity       = 10
#   min_capacity       = 3
#   resource_id        = "service/${var.ecs_cluster_name}/${aws_ecs_service.ai_service.name}"
#   scalable_dimension = "ecs:service:DesiredCount"
#   service_namespace  = "ecs"
# }
#
# resource "aws_appautoscaling_policy" "ai_service_cpu" {
#   name               = "ai-service-cpu-scaling"
#   policy_type        = "TargetTrackingScaling"
#   resource_id        = aws_appautoscaling_target.ai_service.resource_id
#   scalable_dimension = aws_appautoscaling_target.ai_service.scalable_dimension
#   service_namespace  = aws_appautoscaling_target.ai_service.service_namespace
#
#   target_tracking_scaling_policy_configuration {
#     predefined_metric_specification {
#       predefined_metric_type = "ECSServiceAverageCPUUtilization"
#     }
#     target_value = 70.0
#   }
# }

