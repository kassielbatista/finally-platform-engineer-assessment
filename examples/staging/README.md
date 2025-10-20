# AI Service - Staging Environment

This example demonstrates deploying the AI service to a staging environment.

## Overview

This configuration shows how a product team would use the reusable service module to deploy the AI-powered financial advisory service in staging. The staging environment is configured for:

- Lower resource allocation (cost optimization)
- More verbose logging for debugging
- Shorter log retention periods
- Experimental feature flags enabled

## Prerequisites

Before deploying, ensure we have:

1. AWS credentials configured (`aws configure` or environment variables)
2. An existing VPC with appropriate networking setup
3. An Application Load Balancer with security group
4. Secrets stored in AWS Secrets Manager
5. Docker images pushed to ECR

## Usage

### 1. Initialize Terraform

```bash
cd examples/staging
terraform init
```

### 2. Review Variables

Edit `variables.tf` or create a `terraform.tfvars` file with the actual values:

```hcl
aws_region            = "us-east-1"
vpc_id                = "vpc-actual-id"
alb_security_group_id = "sg-actual-id"
docker_image_uri      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/ai-service:v1.2.3"
```

### 3. Plan Deployment

```bash
terraform plan
```

### 4. Apply Configuration

```bash
terraform apply
```

### 5. Verify Deployment

```bash
# Check task definition
aws ecs describe-task-definition --task-definition ai-service-staging

# Check logs
aws logs tail /ecs/ai-service-staging --follow
```

## Configuration Details

### Resource Sizing
- **CPU**: 512 units (0.5 vCPU)
- **Memory**: 1024 MB (1 GB)
- Suitable for development and testing workloads

### IAM Permissions
- Read access to `finally-ai-models-staging` S3 bucket
- Write access to CloudWatch Logs
- Additional permissions can be added via module variables

### Environment Variables
- `ENVIRONMENT`: staging
- `LOG_LEVEL`: debug (verbose logging)
- `FEATURE_FLAGS`: experimental features enabled
- See `main.tf` for complete list

### Log Retention
- 14 days (shorter than production to reduce costs)

## Cleanup

To destroy the resources:

```bash
terraform destroy
```