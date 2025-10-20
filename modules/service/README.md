# Service Module

A reusable Terraform module for deploying secure, containerized microservices on AWS ECS Fargate.

## Overview

This module provisions all the core infrastructure components needed to run a containerized application on AWS, following security best practices and least-privilege principles. It's designed to be consumed by product teams to quickly deploy new services without having to write infrastructure code from scratch.

## Features

- **Secure by Default**: Implements least-privilege IAM roles and secure networking patterns
- **Modular & Reusable**: Parameterized for use across multiple services and environments
- **Production Ready**: Includes logging, health checks, and proper resource tagging
- **Extensible**: Supports custom IAM policies and environment-specific configurations

## Resources Created

1. **IAM Roles**
   - Task Execution Role (for ECS agent operations)
   - Task Role (for application permissions)
   - Least-privilege policies for S3 and CloudWatch access

2. **Security Group**
   - Inbound traffic restricted to ALB only
   - All outbound traffic allowed

3. **CloudWatch Log Group**
   - Configurable retention period
   - Organized by service name

4. **ECS Task Definition**
   - Fargate-compatible
   - Configurable CPU/memory
   - Supports environment variables and secrets
   - Optional health checks

## Usage

```hcl
module "ai_service" {
  source = "../../modules/service"

  service_name          = "ai-service-staging"
  environment           = "staging"
  vpc_id                = "vpc-12345678"
  alb_security_group_id = "sg-87654321"
  docker_image_uri      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/ai-service:v1.0.0"
  
  # Compute resources
  cpu    = 512
  memory = 1024
  
  # IAM permissions
  s3_read_buckets = ["finally-ai-models"]
  
  # Logging
  log_retention_days = 30
  
  # Application configuration
  container_port = 8080
  environment_variables = {
    ENV           = "staging"
    LOG_LEVEL     = "info"
    API_VERSION   = "v1"
  }
  
  tags = {
    Team    = "ai-platform"
    Project = "financial-advisory"
  }
}
```

## Input Variables

### Required Variables

| Name | Description | Type |
|------|-------------|------|
| `service_name` | Name of the service | `string` |
| `environment` | Environment name (development, staging, production) | `string` |
| `vpc_id` | VPC ID for the security group | `string` |
| `alb_security_group_id` | Security group ID of the load balancer | `string` |
| `docker_image_uri` | Docker image URI to deploy | `string` |

### Optional Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `aws_region` | AWS region | `string` | `us-east-1` |
| `cpu` | CPU units (256, 512, 1024, 2048, 4096) | `number` | `256` |
| `memory` | Memory in MB | `number` | `512` |
| `container_port` | Container listening port | `number` | `8080` |
| `s3_read_buckets` | S3 buckets for read access | `list(string)` | `[]` |
| `s3_write_buckets` | S3 buckets for write access | `list(string)` | `[]` |
| `log_retention_days` | CloudWatch log retention | `number` | `30` |
| `environment_variables` | Environment variables | `map(string)` | `{}` |
| `secrets` | Secrets from Secrets Manager/Parameter Store | `map(string)` | `{}` |
| `health_check_enabled` | Enable health checks | `bool` | `false` |
| `tags` | Additional resource tags | `map(string)` | `{}` |

See `variables.tf` for complete list and validation rules.

## Outputs

| Name | Description |
|------|-------------|
| `task_definition_arn` | ARN of the ECS task definition |
| `task_role_arn` | ARN of the task IAM role |
| `task_execution_role_arn` | ARN of the task execution IAM role |
| `security_group_id` | ID of the service security group |
| `log_group_name` | Name of the CloudWatch log group |
| `container_port` | Container listening port |

See `outputs.tf` for complete list.

## Security Considerations

### Least Privilege IAM
- Task execution role has minimal permissions (pull images, write logs)
- Task role follows principle of least privilege
- S3 access is scoped to specific buckets only
- CloudWatch logs access is scoped to service's own log group

### Network Security
- Security group restricts inbound to ALB only
- No direct internet ingress
- All resources are tagged for audit trails

### Secrets Management
- Supports AWS Secrets Manager and SSM Parameter Store
- Secrets are marked as sensitive in Terraform
- Never logged or exposed in task definitions

## Best Practices

1. **Version Control**: Always pin Docker image tags
2. **Resource Sizing**: Use appropriate CPU/memory for your workload
3. **Log Retention**: Set based on compliance requirements (7-90 days recommended)
4. **Health Checks**: Enable for production deployments
5. **Tagging**: Include team, project, and cost center tags

## Requirements

- Terraform >= 1.0
- AWS Provider >= 4.0
- Existing VPC and ALB security group

## License

Internal use at Finally - All rights reserved

