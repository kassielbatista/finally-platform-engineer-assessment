/**
 * Staging Environment - AI Service Deployment
 * 
 * This example demonstrates how a product team would deploy the AI service
 * to a staging environment using the reusable service module.
 */

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Recommended: Use remote state backend for team collaboration
  # backend "s3" {
  #   bucket         = "finally-terraform-state"
  #   key            = "ai-service/staging/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "staging"
      ManagedBy   = "terraform"
      Team        = "ai-platform"
      Project     = "financial-advisory"
      CostCenter  = "engineering"
    }
  }
}

# Data sources for existing infrastructure
data "aws_vpc" "main" {
  # In a real environment, we'd fetch the VPC by tag or ID
  # For this example, we'll use a variable
  id = var.vpc_id
}

data "aws_security_group" "alb" {
  # In a real environment, we'd fetch the ALB security group
  # For this example, we'll use a variable
  id = var.alb_security_group_id
}

# Deploy the AI service using the reusable module
module "ai_service" {
  source = "../../modules/service"

  # Service identification
  service_name = "ai-service-staging"
  environment  = "staging"

  # Networking
  vpc_id                = data.aws_vpc.main.id
  alb_security_group_id = data.aws_security_group.alb.id
  container_port        = 8080

  # Container image
  docker_image_uri = var.docker_image_uri
  aws_region       = var.aws_region

  # Compute resources (smaller for staging)
  cpu    = 512
  memory = 1024

  # IAM permissions - least privilege
  s3_read_buckets = [
    "finally-ai-models-staging"
  ]

  # Optional: Write access if needed
  # s3_write_buckets = [
  #   "finally-ai-outputs-staging"
  # ]

  # Logging configuration
  log_retention_days = 14 # Shorter retention for staging

  # Application configuration
  environment_variables = {
    ENVIRONMENT     = "staging"
    LOG_LEVEL       = "debug" # More verbose logging in staging
    API_VERSION     = "v1"
    FEATURE_FLAGS   = "experimental_features_enabled"
    MODEL_BUCKET    = "finally-ai-models-staging"
    MAX_REQUESTS    = "100"
    TIMEOUT_SECONDS = "30"
  }

  # Secrets (ARNs from AWS Secrets Manager)
  secrets = {
    DATABASE_URL = var.database_url_secret_arn
    API_KEY      = var.api_key_secret_arn
  }

  # Health check configuration
  health_check_enabled      = true
  health_check_command      = ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"]
  health_check_interval     = 30
  health_check_timeout      = 5
  health_check_retries      = 3
  health_check_start_period = 60

  # Additional tags
  tags = {
    Owner       = "platform-team"
    Description = "AI-powered financial advisory service - Staging"
  }
}

# Optional: Create ECS Service (if we have an existing cluster)
# resource "aws_ecs_service" "ai_service" {
#   name            = "ai-service-staging"
#   cluster         = var.ecs_cluster_id
#   task_definition = module.ai_service.task_definition_arn
#   desired_count   = 2
#   launch_type     = "FARGATE"
#
#   network_configuration {
#     subnets          = var.private_subnet_ids
#     security_groups  = [module.ai_service.security_group_id]
#     assign_public_ip = false
#   }
#
#   load_balancer {
#     target_group_arn = var.target_group_arn
#     container_name   = "ai-service-staging"
#     container_port   = 8080
#   }
# }

