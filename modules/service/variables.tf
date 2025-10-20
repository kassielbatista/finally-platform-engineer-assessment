/**
 * Service Module - Input Variables
 * 
 * Configurable inputs for the reusable service module.
 * All variables include descriptions and validation rules where appropriate.
 */

# Required Variables

variable "service_name" {
  description = "Name of the service (used for resource naming and tagging)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.service_name))
    error_message = "Service name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "environment" {
  description = "Environment name (e.g., staging, production)"
  type        = string

  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "Environment must be one of: development, staging, production."
  }
}

variable "vpc_id" {
  description = "ID of the VPC where the service will be deployed"
  type        = string
}

variable "alb_security_group_id" {
  description = "Security Group ID of the Application Load Balancer"
  type        = string
}

variable "docker_image_uri" {
  description = "Docker image URI to deploy (e.g., ECR repository URI with tag)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9.-]+/[a-z0-9.-]+:[a-z0-9.-]+$", var.docker_image_uri)) || can(regex("^[0-9]+\\.dkr\\.ecr\\.[a-z0-9-]+\\.amazonaws\\.com/.+:.+$", var.docker_image_uri))
    error_message = "Docker image URI must be in valid format (e.g., registry/image:tag or ECR URI)."
  }
}

variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

# Compute Resources

variable "cpu" {
  description = "CPU units for the task (1 vCPU = 1024 units). Valid values: 256, 512, 1024, 2048, 4096"
  type        = number
  default     = 256

  validation {
    condition     = contains([256, 512, 1024, 2048, 4096], var.cpu)
    error_message = "CPU must be one of: 256, 512, 1024, 2048, 4096."
  }
}

variable "memory" {
  description = "Memory for the task in MB. Must be compatible with CPU value (see AWS Fargate documentation)"
  type        = number
  default     = 512

  validation {
    condition     = var.memory >= 512 && var.memory <= 30720
    error_message = "Memory must be between 512 MB and 30720 MB."
  }
}

# Networking

variable "container_port" {
  description = "Port on which the container listens"
  type        = number
  default     = 8080

  validation {
    condition     = var.container_port > 0 && var.container_port < 65536
    error_message = "Container port must be between 1 and 65535."
  }
}

# IAM Permissions

variable "s3_read_buckets" {
  description = "List of S3 bucket names that the service needs read access to"
  type        = list(string)
  default     = []
}

variable "s3_write_buckets" {
  description = "List of S3 bucket names that the service needs write access to"
  type        = list(string)
  default     = []
}

variable "additional_iam_policy_statements" {
  description = "Additional IAM policy statements to attach to the task role (for extensibility)"
  type = list(object({
    sid       = string
    effect    = string
    actions   = list(string)
    resources = list(string)
  }))
  default = []
}

# Logging

variable "log_retention_days" {
  description = "Number of days to retain logs in CloudWatch"
  type        = number
  default     = 30

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653], var.log_retention_days)
    error_message = "Log retention days must be a valid CloudWatch Logs retention value."
  }
}

# Environment Configuration

variable "environment_variables" {
  description = "Map of environment variables to pass to the container"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Map of secrets to inject into the container (key = env var name, value = ARN of secret in Secrets Manager or Parameter Store)"
  type        = map(string)
  default     = {}
  sensitive   = true
}

# Health Check Configuration

variable "health_check_enabled" {
  description = "Enable container health check"
  type        = bool
  default     = false
}

variable "health_check_command" {
  description = "Health check command (e.g., ['CMD-SHELL', 'curl -f http://localhost:8080/health || exit 1'])"
  type        = list(string)
  default     = ["CMD-SHELL", "exit 0"]
}

variable "health_check_interval" {
  description = "Health check interval in seconds"
  type        = number
  default     = 30
}

variable "health_check_timeout" {
  description = "Health check timeout in seconds"
  type        = number
  default     = 5
}

variable "health_check_retries" {
  description = "Number of health check retries"
  type        = number
  default     = 3
}

variable "health_check_start_period" {
  description = "Grace period for container startup in seconds"
  type        = number
  default     = 0
}

# Tags

variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}

