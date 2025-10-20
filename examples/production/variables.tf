/**
 * Production Environment - Variables
 */

variable "aws_region" {
  description = "AWS region for production environment"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "VPC ID for production environment"
  type        = string
  default = "vpc-0fedcba9876543210"
}

variable "alb_security_group_id" {
  description = "Security group ID of the Application Load Balancer"
  type        = string
  default = "sg-0fedcba9876543210"
}

variable "docker_image_uri" {
  description = "Docker image URI for the AI service (should use specific version tag)"
  type        = string
  default = "123456789012.dkr.ecr.us-east-1.amazonaws.com/ai-service:v1.2.3"
}

variable "database_url_secret_arn" {
  description = "ARN of the database URL secret in AWS Secrets Manager"
  type        = string
  default = "arn:aws:secretsmanager:us-east-1:123456789012:secret:production/ai-service/db-url-MnOpQr"
}

variable "api_key_secret_arn" {
  description = "ARN of the API key secret in AWS Secrets Manager"
  type        = string
  default = "arn:aws:secretsmanager:us-east-1:123456789012:secret:production/ai-service/api-key-StUvWx"
}

variable "encryption_key_secret_arn" {
  description = "ARN of the encryption key secret in AWS Secrets Manager"
  type        = string
  default = "arn:aws:secretsmanager:us-east-1:123456789012:secret:production/ai-service/encryption-key-YzAbCd"
}

variable "datadog_api_key_secret_arn" {
  description = "ARN of the Datadog API key secret in AWS Secrets Manager"
  type        = string
  default = "arn:aws:secretsmanager:us-east-1:123456789012:secret:production/datadog/api-key-EfGhIj"
}

# Optional variables for ECS Service deployment
# variable "ecs_cluster_id" {
#   description = "ECS cluster ID for production"
#   type        = string
# }
#
# variable "ecs_cluster_name" {
#   description = "ECS cluster name for production"
#   type        = string
# }
#
# variable "private_subnet_ids" {
#   description = "Private subnet IDs for ECS tasks"
#   type        = list(string)
# }
#
# variable "target_group_arn" {
#   description = "ALB target group ARN"
#   type        = string
# }

