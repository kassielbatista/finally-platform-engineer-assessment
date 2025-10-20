/**
 * Staging Environment - Variables
 */

variable "aws_region" {
  description = "AWS region for staging environment"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "VPC ID for staging environment"
  type        = string
  # Example value - replace with real VPC ID
  default = "vpc-0123456789abcdef0"
}

variable "alb_security_group_id" {
  description = "Security group ID of the Application Load Balancer"
  type        = string
  # Example value - replace with real ALB security group ID
  default = "sg-0123456789abcdef0"
}

variable "docker_image_uri" {
  description = "Docker image URI for the AI service"
  type        = string
  # Example ECR URI - replace with real image
  default = "123456789012.dkr.ecr.us-east-1.amazonaws.com/ai-service:staging-latest"
}

variable "database_url_secret_arn" {
  description = "ARN of the database URL secret in AWS Secrets Manager"
  type        = string
  # Example ARN - replace with real secret
  default = "arn:aws:secretsmanager:us-east-1:123456789012:secret:staging/ai-service/db-url-AbCdEf"
}

variable "api_key_secret_arn" {
  description = "ARN of the API key secret in AWS Secrets Manager"
  type        = string
  # Example ARN - replace with real secret
  default = "arn:aws:secretsmanager:us-east-1:123456789012:secret:staging/ai-service/api-key-GhIjKl"
}

# Optional variables for ECS Service deployment
# variable "ecs_cluster_id" {
#   description = "ECS cluster ID"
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

