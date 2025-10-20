# Finally Platform Engineering Assessment

## Overview

This repository contains a production-ready, reusable Infrastructure as Code (IaC) module for deploying containerized microservices on AWS. The module enables product engineering teams to deploy services quickly, securely, and consistently while following security best practices and compliance requirements.

**Author**: Kassiel Batista  
**Assessment Date**: October 2025  
**IaC Tool**: Terraform 1.12+

---

## Table of Contents

1. [Architecture](#architecture)
2. [Module Design & Usage](#module-design--usage)
3. [Quick Start](#quick-start)
4. [CI/CD Pipeline](#cicd-pipeline)
5. [Security & Compliance](#security--compliance)
6. [Assumptions & Trade-offs](#assumptions--trade-offs)
7. [Repository Structure](#repository-structure)

---

## Architecture

### High-Level Platform Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              AWS Cloud (Region: us-east-1)                  │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────────┐ │
│  │                         VPC (10.0.0.0/16)                              │ │
│  │                                                                        │ │
│  │  ┌─────────────────────┐          ┌─────────────────────┐              │ │
│  │  │  Public Subnet      │          │  Public Subnet      │              │ │
│  │  │  (us-east-1a)       │          │  (us-east-1b)       │              │ │
│  │  │                     │          │                     │              │ │
│  │  │  ┌──────────────┐   │          │  ┌──────────────┐   │              │ │
│  │  │  │ NAT Gateway  │   │          │  │ NAT Gateway  │   │              │ │
│  │  │  └──────────────┘   │          │  └──────────────┘   │              │ │
│  │  └─────────────────────┘          └─────────────────────┘              │ │
│  │           │                                 │                          │ │
│  │  ┌────────▼─────────────────────────────────▼─────────────────────┐    │ │
│  │  │              Application Load Balancer (ALB)                    │   │ │
│  │  │              - HTTPS (443) Listener                             │   │ │
│  │  │              - Health Checks                                    │   │ │
│  │  │              - SSL/TLS Termination                              │   │ │
│  │  └────────┬─────────────────────────────────┬─────────────────────┘    │ │
│  │           │                                  │                         │ │
│  │  ┌────────▼─────────────┐          ┌────────▼─────────────┐            │ │
│  │  │ Private Subnet       │          │ Private Subnet       │            │ │
│  │  │ (us-east-1a)         │          │ (us-east-1b)         │            │ │
│  │  │                      │          │                      │            │ │
│  │  │  ┌───────────────┐   │          │  ┌───────────────┐   │            │ │
│  │  │  │ ECS Task      │   │          │  │ ECS Task      │   │            │ │
│  │  │  │ (Fargate)     │   │          │  │ (Fargate)     │   │            │ │
│  │  │  │               │   │          │  │               │   │            │ │
│  │  │  │ AI Service    │   │          │  │ AI Service    │   │            │ │
│  │  │  │ Container     │   │          │  │ Container     │   │            │ │
│  │  │  └───────┬───────┘   │          │  └───────┬───────┘   │            │ │
│  │  │          │           │          │          │           │            │ │
│  │  │  ┌───────────────┐   │          │  ┌───────────────┐   │            │ │
│  │  │  │ Other Service │   │          │  │ Other Service │   │            │ │
│  │  │  │ (Using same   │   │          │  │ (Using same   │   │            │ │
│  │  │  │  module)      │   │          │  │  module)      │   │            │ │
│  │  │  └───────────────┘   │          │  └───────────────┘   │            │ │
│  │  └──────────────────────┘          └──────────────────────┘            │ │
│  │                                                                        │ │
│  └────────────────────────────────────────────────────────────────────────┘ │
│                                                                             │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐           │
│  │  AWS Secrets     │  │  CloudWatch      │  │  S3 Buckets      │           │
│  │  Manager         │  │  Logs            │  │  - AI Models     │           │
│  │  - DB URLs       │  │  - /ecs/service  │  │  - Training Data │           │
│  │  - API Keys      │  │  - Retention     │  │  - Outputs       │           │
│  │  - Encryption    │  │                  │  │                  │           │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘           │
│                                                                             │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐           │
│  │  ECR             │  │  RDS/Aurora      │  │  ElastiCache     │           │
│  │  - Docker Images │  │  - PostgreSQL    │  │  - Redis         │           │
│  │  - Image Scanning│  │  - Multi-AZ      │  │  - Sessions      │           │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘           │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│                          External Integrations                              │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Datadog     │  │  GitHub      │  │  PagerDuty   │  │  SonarQube   │     │
│  │  Monitoring  │  │  Source      │  │  Incidents   │  │  Code Quality│     │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Service Module Architecture

The reusable service module provisions the following components:

```
┌─────────────────────────────────────────────────────────────────┐
│                       Service Module                            │
│                                                                 │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ Input Variables                                            │ │
│  │  - service_name, environment, vpc_id                       │ │
│  │  - docker_image_uri, cpu, memory                           │ │
│  │  - s3_read_buckets, s3_write_buckets                       │ │
│  │  - environment_variables, secrets                          │ │
│  └────────────────────────────────────────────────────────────┘ │
│                              │                                  │
│                              ▼                                  │
│  ┌─────────────────┐  ┌─────────────────┐  ┌────────────────┐   │
│  │ IAM Roles       │  │ Security Group  │  │ CloudWatch     │   │
│  │                 │  │                 │  │ Log Group      │   │
│  │ • Task Role     │  │ • Ingress from  │  │                │   │
│  │   - S3 Read     │  │   ALB only      │  │ • Retention    │   │
│  │   - S3 Write    │  │ • Egress to all │  │ • Tagging      │   │
│  │   - CW Logs     │  │                 │  │                │   │
│  │                 │  │                 │  │                │   │
│  │ • Execution     │  │                 │  │                │   │
│  │   Role          │  │                 │  │                │   │
│  │   - ECR Pull    │  │                 │  │                │   │
│  │   - CW Logs     │  │                 │  │                │   │
│  └─────────────────┘  └─────────────────┘  └────────────────┘   │
│                              │                                  │
│                              ▼                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ ECS Task Definition                                        │ │
│  │  - Container configuration                                 │ │
│  │  - Resource allocation (CPU/Memory)                        │ │
│  │  - Environment variables & secrets                         │ │
│  │  - Logging configuration                                   │ │
│  │  - Health checks                                           │ │
│  └────────────────────────────────────────────────────────────┘ │
│                              │                                  │
│                              ▼                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ Outputs                                                    │ │
│  │  - task_definition_arn                                     │ │
│  │  - security_group_id                                       │ │
│  │  - log_group_name                                          │ │
│  │  - iam_role_arns                                           │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### Key Architectural Decisions

1. **Fargate over EC2**: Serverless container orchestration reduces operational overhead
2. **Module Separation**: Task definition separate from ECS Service for deployment flexibility
3. **Multi-AZ Deployment**: High availability across availability zones
4. **Private Subnets**: All application containers run in private subnets with no direct internet access
5. **ALB for Ingress**: Centralized traffic management with SSL/TLS termination
6. **Secrets Manager**: Centralized secrets management instead of environment variables

---

## Module Design & Usage

### Design Principles

The service module is built with these principles:

1. **Security by Default**: Least-privilege IAM, network isolation, secrets management
2. **Reusability**: One module, many services, multiple environments
3. **Developer Self-Service**: Product teams can deploy without platform team intervention
4. **Extensibility**: Support for custom IAM policies and configurations
5. **Compliance Ready**: SOC 2 aligned with proper logging and audit trails

### Module Inputs

The module accepts the following input categories:

#### Required Inputs
- **Service Identity**: `service_name`, `environment`
- **Networking**: `vpc_id`, `alb_security_group_id`
- **Container**: `docker_image_uri`

#### Optional Inputs (with sensible defaults)
- **Compute**: `cpu` (default: 256), `memory` (default: 512)
- **Permissions**: `s3_read_buckets`, `s3_write_buckets`, `additional_iam_policy_statements`
- **Configuration**: `environment_variables`, `secrets`
- **Logging**: `log_retention_days` (default: 30)
- **Health Checks**: `health_check_enabled`, `health_check_command`
- **Tagging**: `tags` for custom resource tags

See [modules/service/variables.tf](modules/service/variables.tf) for complete documentation.

### Module Outputs

The module exports these outputs for use by consumers:

- **ECS Resources**: `task_definition_arn`, `task_definition_family`, `task_definition_revision`
- **IAM Resources**: `task_role_arn`, `task_execution_role_arn`
- **Networking**: `security_group_id`, `container_port`
- **Logging**: `log_group_name`, `log_group_arn`

See [modules/service/outputs.tf](modules/service/outputs.tf) for complete documentation.

### Usage Example

```hcl
module "my_service" {
  source = "git::https://github.com/finally/platform-modules.git//service?ref=v1.0.0"

  service_name          = "my-service-production"
  environment           = "production"
  vpc_id                = data.aws_vpc.main.id
  alb_security_group_id = data.aws_security_group.alb.id
  docker_image_uri      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-service:v1.2.3"
  
  cpu    = 1024
  memory = 2048
  
  s3_read_buckets = ["company-data-production"]
  
  environment_variables = {
    ENVIRONMENT = "production"
    LOG_LEVEL   = "info"
  }
  
  secrets = {
    DATABASE_URL = data.aws_secretsmanager_secret_version.db_url.arn
  }
  
  log_retention_days = 90
}
```

### Developer Self-Service Workflow

1. **Product Team Creates Service Repository**
   ```bash
   git clone https://github.com/finally/service-template
   cd my-new-service
   ```

2. **Configure Infrastructure**
   ```hcl
   # infrastructure/main.tf
   module "my_service" {
     source = "git::https://github.com/finally/platform-modules.git//service?ref=v1.0.0"
     # ... configuration
   }
   ```

3. **Run Terraform**
   ```bash
   cd infrastructure
   terraform init
   terraform plan
   terraform apply
   ```

4. **Platform Team Reviews** (via pull request)
   - Automated validation checks
   - Security policy compliance
   - Cost estimation

5. **Deploy to Staging → Production**
   - CI/CD pipeline handles deployment
   - Gradual rollout with circuit breakers
   - Automated rollback on failures

---

## Quick Start

### Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform 1.0+ installed
- Docker for building container images
- Git for version control

### 1. Clone Repository

```bash
git clone <repository-url>
cd finally-platform-engineer-assessment
```

### 2. Review Examples

```bash
# Explore staging example
cd examples/staging
cat README.md

# Explore production example
cd examples/production
cat README.md
```

### 3. Deploy to Staging

```bash
cd examples/staging

# Initialize Terraform
terraform init

# Review planned changes
terraform plan

# Apply changes
terraform apply
```

### 4. Verify Deployment

```bash
# Check task definition
aws ecs describe-task-definition --task-definition ai-service-staging

# View logs
aws logs tail /ecs/ai-service-staging --follow
```

### 5. Deploy to Production

Follow similar steps in `examples/production` with proper approvals.

---

## CI/CD Pipeline

### Product Team Pipeline (Service Deployment)

```
┌──────────────────────────────────────────────────────────────────────────┐
│                     Product Team CI/CD Pipeline                          │
│                                                                          │
│  ┌────────────┐   ┌────────────┐   ┌────────────┐   ┌────────────┐       │
│  │ 1. Code    │   │ 2. Build & │   │ 3. Security│   │ 4. Push to │       │
│  │ Commit     │──▶│ Test       │──▶│ Scan       │──▶│ ECR        │       │
│  │            │   │            │   │            │   │            │       │
│  │ • Git Push │   │ • Unit     │   │ • SonarQube│   │ • Docker   │       │
│  │ • PR Check │   │ • Lint     │   │ • Snyk     │   │ • Image Tag│       │
│  │            │   │ • Docker   │   │ • Trivy    │   │            │       │
│  └────────────┘   └────────────┘   └────────────┘   └────────────┘       │
│                                                             │            │
│                                                             ▼            │
│  ┌────────────┐   ┌────────────┐   ┌────────────┐   ┌────────────┐       │
│  │ 8. Monitor │   │ 7. Deploy  │   │ 6. Manual  │   │ 5. Deploy  │       │
│  │ & Alert    │◀──│ Production │◀──│ Approval   │◀──│ Staging    │       │
│  │            │   │            │   │            │   │            │       │
│  │ • Datadog  │   │ • Blue/    │   │ • Peer     │   │ • Terraform│       │
│  │ • CloudWat │   │   Green    │   │   Review   │   │ • Auto     │       │
│  │ • PagerDuty│   │ • Circuit  │   │ • Platform │   │ • Testing  │       │
│  │            │   │   Breaker  │   │   Team OK  │   │            │       │
│  └────────────┘   └────────────┘   └────────────┘   └────────────┘       │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘
```

### Platform Team Pipeline (Module Updates)

```
┌──────────────────────────────────────────────────────────────────────────┐
│                     Platform Team CI/CD Pipeline                         │
│                                                                          │
│  ┌────────────┐   ┌────────────┐   ┌────────────┐   ┌────────────┐       │
│  │ 1. Module  │   │ 2. Validate│   │ 3. Test    │   │ 4. Security│       │
│  │ Change     │──▶│ Terraform  │──▶│ Module     │──▶│ Review     │       │
│  │            │   │            │   │            │   │            │       │
│  │ • PR       │   │ • Format   │   │ • Deploy   │   │ • tfsec    │       │
│  │ • Branch   │   │ • Validate │   │   to Test  │   │ • Checkov  │       │
│  │            │   │ • Plan     │   │ • Verify   │   │ • Policy   │       │
│  └────────────┘   └────────────┘   └────────────┘   └────────────┘       │
│                                                             │            │
│                                                             ▼            │
│  ┌────────────┐   ┌────────────┐   ┌────────────┐   ┌────────────┐       │
│  │ 8. Notify  │   │ 7. Create  │   │ 6. Merge & │   │ 5. Approval│       │
│  │ Teams      │◀──│ Release    │◀──│ Tag        │◀──│ Process    │       │
│  │            │   │            │   │            │   │            │       │
│  │ • Slack    │   │ • Semantic │   │ • Auto Tag │   │ • Peer     │       │
│  │ • Email    │   │   Version  │   │ • Update   │   │   Review   │       │
│  │ • Docs     │   │ • Release  │   │   Changelog│   │ • Security │       │
│  │            │   │   Notes    │   │            │   │   Approval │       │
│  └────────────┘   └────────────┘   └────────────┘   └────────────┘       │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘
```

### GitHub Actions Workflow (Product Team)

```yaml
# .github/workflows/deploy.yml
name: Deploy Service

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Run tests
        run: |
          npm install
          npm test
          
      - name: SonarQube scan
        uses: sonarsource/sonarqube-scan-action@v1
        env:
          SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
          
  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - name: Build Docker image
        run: docker build -t my-service:${{ github.sha }} .
        
      - name: Security scan
        run: |
          docker run aquasec/trivy my-service:${{ github.sha }}
          
      - name: Push to ECR
        run: |
          aws ecr get-login-password | docker login --username AWS --password-stdin $ECR_REGISTRY
          docker push $ECR_REGISTRY/my-service:${{ github.sha }}
          
  deploy-staging:
    needs: build
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - name: Deploy to staging
        run: |
          cd infrastructure/staging
          terraform init
          terraform apply -auto-approve
          
  deploy-production:
    needs: deploy-staging
    runs-on: ubuntu-latest
    environment: production # Requires manual approval
    steps:
      - name: Deploy to production
        run: |
          cd infrastructure/production
          terraform init
          terraform apply -auto-approve
          
      - name: Notify Datadog
        run: |
          curl -X POST "https://api.datadoghq.com/api/v1/events" \
            -H "DD-API-KEY: ${{ secrets.DD_API_KEY }}" \
            -d '{"title": "Deployment", "text": "Deployed to production"}'
```

### Key CI/CD Components

1. **GitHub Actions**: Primary CI/CD orchestration
2. **SonarQube**: Code quality and security analysis
3. **Trivy/Snyk**: Container image vulnerability scanning
4. **Terraform Cloud**: Remote state management and plan approval
5. **Datadog**: Deployment tracking and monitoring
6. **PagerDuty**: Incident alerting and escalation

### Deployment Strategies

- **Staging**: Automatic deployment on merge to main
- **Production**: Manual approval required, blue/green deployment
- **Rollback**: Automated circuit breaker with automatic rollback
- **Monitoring**: Post-deployment verification for 30 minutes

---

## Security & Compliance

### Security Best Practices Implemented

#### 1. Least Privilege IAM

```hcl
# Task role has minimal permissions
- Read from specific S3 buckets only
- Write to own CloudWatch log group only
- No wildcard (*) permissions
- No cross-account access
```

#### 2. Network Security

```
- Services run in private subnets
- No direct internet access
- Security groups restrict inbound to ALB only
- Outbound internet via NAT Gateway
- VPC Flow Logs enabled for audit
```

#### 3. Secrets Management

```
- AWS Secrets Manager for sensitive data
- No secrets in environment variables
- Automatic rotation supported
- Encryption at rest with KMS
- IAM controls access to secrets
```

#### 4. Data Encryption

```
- ECS tasks use encrypted EBS volumes
- S3 buckets encrypted with KMS
- RDS encrypted at rest
- TLS 1.3 for data in transit
- CloudWatch logs encrypted
```

#### 5. Logging & Audit

```
- All API calls logged via CloudTrail
- Application logs in CloudWatch
- VPC Flow Logs enabled
- ALB access logs to S3
- Configurable retention periods
```

### SOC 2 Compliance

The module design supports SOC 2 compliance requirements:

#### Trust Service Criteria Coverage

**Security (CC6)**
- Logical and physical access controls (IAM, security groups)
- Protection against unauthorized access (network isolation)
- Security incident detection and response (CloudWatch, Datadog)

**Availability (A1)**
- Multi-AZ deployment for high availability
- Monitoring and alerting (Datadog, PagerDuty)
- Automated recovery and failover

**Confidentiality (C1)**
- Encryption at rest and in transit
- Access controls and authentication
- Secure secrets management

**Processing Integrity (PI1)**
- Input validation
- Error handling and logging
- Monitoring and alerting

**Privacy (P1-P8)**
- Data classification and tagging
- Access controls
- Audit logging and retention

#### Compliance Features

1. **Audit Logging**: All resources tagged, CloudTrail enabled, 90-day log retention
2. **Access Control**: Least-privilege IAM, MFA enforcement, role-based access
3. **Encryption**: All data encrypted at rest and in transit
4. **Change Management**: Infrastructure as code, peer review, approval workflows
5. **Monitoring**: Real-time monitoring, alerting, incident response
6. **Disaster Recovery**: Multi-AZ, automated backups, tested recovery procedures

### Security Scanning & Validation

```bash
# Terraform security scanning
terraform init
tfsec .
checkov -d .

# Container image scanning
docker scan my-service:latest
trivy image my-service:latest

# Infrastructure testing
terraform plan
terratest
```

---

## Assumptions & Trade-offs

### Assumptions

1. **Existing Infrastructure**
   - VPC with public and private subnets already exists
   - Application Load Balancer (ALB) is provisioned
   - ECS cluster is available (or will be created separately)
   - Route 53, ACM certificates configured

2. **Container Runtime**
   - Services run on AWS Fargate (not EC2)
   - Docker images are stored in Amazon ECR
   - Containers expose a single HTTP port

3. **Networking**
   - Services are stateless and can run in multiple AZs
   - All services behind ALB (no direct public access)
   - Outbound internet access via NAT Gateway

4. **State Management**
   - Terraform state stored in S3 with DynamoDB locking
   - State is shared across team with proper locking
   - Remote state for cross-stack references

5. **Secret Management**
   - Secrets are pre-created in AWS Secrets Manager
   - Secret rotation is managed separately
   - No inline secrets in Terraform

### Trade-offs

#### 1. Module Scope: Task Definition Only

**Decision**: Module creates task definition, not ECS Service

**Rationale**:
- Pro: More flexible for different deployment patterns
- Pro: Supports both ECS Service and one-off tasks
- Pro: Easier to integrate with CI/CD pipelines
- Con: Requires consumers to create ECS Service separately

**Alternative**: Could include ECS Service in module, but reduces flexibility

#### 2. Fargate vs EC2 ECS

**Decision**: Fargate-only (no EC2 launch type)

**Rationale**:
- Pro: No server management, simplified operations
- Pro: Better isolation between services
- Pro: Pay per task, not per instance
- Con: Higher cost per vCPU/GB than EC2
- Con: Limited customization (can't SSH into hosts)

**Alternative**: EC2 for cost optimization at scale, but increases operational complexity

#### 3. All Outbound Traffic Allowed

**Decision**: Security group allows all outbound (0.0.0.0/0)

**Rationale**:
- Pro: Services can call external APIs, download packages
- Pro: Simpler to configure and maintain
- Con: Less restrictive than ideal zero-trust model

**Alternative**: Whitelist specific outbound destinations, but requires more maintenance

#### 4. Single Container Per Task

**Decision**: One container per task definition

**Rationale**:
- Pro: Simpler deployment and scaling
- Pro: Easier troubleshooting and logging
- Pro: Independent versioning and updates
- Con: No sidecar containers (e.g., log forwarders, proxies)

**Alternative**: Support multi-container tasks, but increases complexity

#### 5. Shared VPC Model

**Decision**: All services share the same VPC

**Rationale**:
- Pro: Simpler networking, no VPC peering needed
- Pro: Lower costs (fewer NAT Gateways, etc.)
- Pro: Easier service-to-service communication
- Con: Less isolation between teams/services
- Con: Blast radius of network issues is larger

**Alternative**: VPC per service/team for stronger isolation

#### 6. Log Retention Default: 30 Days

**Decision**: Default log retention is 30 days (configurable)

**Rationale**:
- Pro: Balance between cost and retention
- Pro: Sufficient for most debugging scenarios
- Pro: Can be overridden for compliance (90+ days)
- Con: May not meet some compliance requirements by default

**Alternative**: Longer default retention, but increases CloudWatch costs

### Future Enhancements

1. **Service Mesh**: Add AWS App Mesh for advanced traffic management
2. **Auto-scaling**: Include auto-scaling policies in module
3. **Multi-Region**: Support for multi-region deployments
4. **Observability**: Built-in OpenTelemetry instrumentation
5. **Cost Optimization**: Fargate Spot support for non-production
6. **GitOps**: ArgoCD or Flux for Kubernetes-style deployment

---

## Repository Structure

```
.
├── README.md                          # This file
├── modules/
│   └── service/                       # Reusable service module
│       ├── main.tf                    # Main resource definitions
│       ├── variables.tf               # Input variables
│       ├── outputs.tf                 # Output values
│       └── README.md                  # Module documentation
│
├── examples/
│   ├── staging/                       # Staging environment example
│   │   ├── main.tf                    # Staging configuration
│   │   ├── variables.tf               # Staging variables
│   │   ├── outputs.tf                 # Staging outputs
│   │   └── README.md                  # Staging documentation
│   │
│   └── production/                    # Production environment example
│       ├── main.tf                    # Production configuration
│       ├── variables.tf               # Production variables
│       ├── outputs.tf                 # Production outputs
│       └── README.md                  # Production documentation
│
├── .gitignore                         # Git ignore rules
```

---

## Validation & Testing

### Module Validation

```bash
# Format check
terraform fmt -check -recursive

# Validation
cd modules/service
terraform init
terraform validate

# Security scanning
tfsec .
checkov -d .
```

### Example Validation

```bash
# Staging
cd examples/staging
terraform init
terraform validate
terraform plan

# Production
cd examples/production
terraform init
terraform validate
terraform plan
```