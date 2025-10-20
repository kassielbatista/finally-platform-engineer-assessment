# AI Service - Production Environment

This example demonstrates deploying the AI service to a production environment with production-grade configurations.

## Overview

This configuration shows how a product team would use the reusable service module to deploy the AI-powered financial advisory service in production. The production environment is configured for:

- Higher resource allocation for performance
- Longer log retention for compliance (SOC 2)
- Production-only logging level (info)
- Stable features only (no experimental flags)
- Enhanced monitoring and metrics

## Prerequisites

Before deploying to production, ensure:

1. **AWS Infrastructure**
   - Production VPC with proper networking
   - Application Load Balancer configured
   - Private subnets for ECS tasks
   - NAT Gateway for outbound traffic

2. **Security**
   - All secrets stored in AWS Secrets Manager
   - KMS keys configured for encryption
   - IAM roles reviewed and approved
   - Security group rules validated

3. **Compliance**
   - SOC 2 compliance requirements verified
   - Audit logging enabled
   - Backup and disaster recovery plan in place

4. **CI/CD**
   - Production deployment pipeline configured
   - Manual approval gates enabled
   - Rollback procedures documented

## Usage

### 1. Initialize Terraform

```bash
cd examples/production
terraform init
```

### 2. Configure Variables

Create a `terraform.tfvars` file with production values:

```hcl
aws_region            = "us-east-1"
vpc_id                = "vpc-production-id"
alb_security_group_id = "sg-production-alb-id"
docker_image_uri      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/ai-service:v1.2.3"

# Secrets (never hardcode actual secret values)
database_url_secret_arn   = "arn:aws:secretsmanager:us-east-1:...:secret:prod/db-url"
api_key_secret_arn        = "arn:aws:secretsmanager:us-east-1:...:secret:prod/api-key"
encryption_key_secret_arn = "arn:aws:secretsmanager:us-east-1:...:secret:prod/encryption"
datadog_api_key_secret_arn = "arn:aws:secretsmanager:us-east-1:...:secret:prod/datadog"
```

**Important**: Never commit `terraform.tfvars` to version control!

### 3. Plan Deployment

```bash
terraform plan -out=production.tfplan
```

Review the plan carefully. Have it peer-reviewed before applying.

### 4. Apply Configuration (with approval)

```bash
# In a CI/CD pipeline, this would require manual approval
terraform apply production.tfplan
```

### 5. Verify Deployment

```bash
# Verify task definition
aws ecs describe-task-definition \
  --task-definition ai-service-production

# Check CloudWatch logs
aws logs tail /ecs/ai-service-production --follow

# Monitor metrics in Datadog
# https://app.datadoghq.com/dashboard/...
```

## Production Configuration Details

### Resource Sizing
- **CPU**: 1024 units (1 vCPU)
- **Memory**: 2048 MB (2 GB)
- **Desired Count**: 3 (for high availability)
- **Auto-scaling**: 3-10 tasks based on CPU/memory

### High Availability
- Multi-AZ deployment
- Rolling deployment strategy (100% minimum healthy)
- Deployment circuit breaker enabled
- Automatic rollback on failure

### Security
- Secrets managed via AWS Secrets Manager
- Encryption at rest and in transit
- Least-privilege IAM policies
- Network isolation (private subnets only)
- SOC 2 compliant logging and monitoring

### Monitoring & Observability
- CloudWatch Logs (90-day retention)
- Datadog APM integration
- Custom metrics enabled
- Health checks every 30 seconds
- Alerting on errors and performance degradation

### Compliance
- **Log Retention**: 90 days (SOC 2 requirement)
- **Encryption**: All data encrypted
- **Audit Trail**: All resource changes tagged
- **Access Control**: Least-privilege IAM
- **Data Classification**: Confidential

## Deployment Best Practices

### 1. Blue/Green Deployments
Consider using blue/green deployment strategy for zero-downtime updates:
- Deploy new task definition
- Shift traffic gradually
- Monitor for errors
- Roll back if needed

### 2. Version Pinning
- **Always** use specific Docker image tags (never `latest`)
- Use semantic versioning (e.g., `v1.2.3`)
- Document changes in CHANGELOG.md

### 3. Change Management
- All production changes require approval
- Deploy during maintenance windows
- Have rollback plan ready
- Monitor for 30+ minutes post-deployment

### 4. Disaster Recovery
- Regular backups of configurations
- Infrastructure code in version control
- Documented recovery procedures
- Tested failover scenarios

## Monitoring and Alerts

### CloudWatch Metrics
- `CPUUtilization`
- `MemoryUtilization`
- `TargetResponseTime`
- `HTTPCode_Target_5XX_Count`

### Datadog Dashboards
- Application Performance Monitoring (APM)
- Infrastructure monitoring
- Log aggregation
- Custom business metrics

### Alert Thresholds
- CPU > 80% for 5 minutes
- Memory > 85% for 5 minutes
- Error rate > 1% for 2 minutes
- Response time > 500ms (p95)

## Rollback Procedure

If issues are detected post-deployment:

```bash
# 1. Identify the previous stable task definition
aws ecs describe-task-definition \
  --task-definition ai-service-production \
  --query 'taskDefinition.revision'

# 2. Update ECS service to use previous revision
aws ecs update-service \
  --cluster production-cluster \
  --service ai-service-production \
  --task-definition ai-service-production:<previous-revision>

# 3. Monitor rollback
aws ecs describe-services \
  --cluster production-cluster \
  --services ai-service-production
```

## Cleanup

**WARNING**: Never run `terraform destroy` in production without proper authorization and backups!
