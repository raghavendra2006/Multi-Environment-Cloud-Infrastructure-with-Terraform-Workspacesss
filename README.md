# Multi-Environment Cloud Infrastructure with Terraform Workspaces

[![Terraform](https://img.shields.io/badge/Terraform-v1.6+-purple?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-Cloud-orange?logo=amazon-aws)](https://aws.amazon.com/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

A production-ready, multi-environment AWS infrastructure managed from a **single Terraform codebase** using **workspaces**. This project provisions isolated development, staging, and production environments with automated CI/CD, cost estimation, and state locking.

---

## 📋 Table of Contents

- [Architecture Overview](#architecture-overview)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Quick Start Guide](#quick-start-guide)
- [Workspace Management](#workspace-management)
- [Environment Configuration](#environment-configuration)
- [CI/CD Pipeline](#cicd-pipeline)
- [Security Considerations](#security-considerations)
- [Cost Management](#cost-management)
- [Cleanup](#cleanup)

---

## 🏗️ Architecture Overview

### Infrastructure Diagram

```mermaid
graph TB
    subgraph "AWS Cloud - us-east-1"
        subgraph "VPC (10.x.0.0/16)"
            subgraph "Public Subnets"
                IGW["Internet Gateway"]
                ALB["Application Load Balancer"]
                NAT["NAT Gateway"]
            end

            subgraph "Public Subnet AZ-1"
                EC2_1["EC2 Instance<br/>App Server 1"]
            end

            subgraph "Public Subnet AZ-2"
                EC2_2["EC2 Instance<br/>App Server 2"]
            end

            subgraph "Private Subnets"
                subgraph "Private Subnet AZ-1"
                    RDS_Primary["RDS PostgreSQL<br/>Primary"]
                end
                subgraph "Private Subnet AZ-2"
                    RDS_Standby["RDS PostgreSQL<br/>Standby (Prod)"]
                end
            end
        end

        S3["S3 Bucket<br/>Terraform State"]
        DDB["DynamoDB<br/>State Locking"]
        CW["CloudWatch<br/>Alarms & Metrics"]
    end

    Users["👥 Users"] --> IGW
    IGW --> ALB
    ALB --> EC2_1
    ALB --> EC2_2
    EC2_1 --> NAT
    EC2_2 --> NAT
    EC2_1 --> RDS_Primary
    EC2_2 --> RDS_Primary
    RDS_Primary -.->|"Multi-AZ Replication<br/>(Production Only)"| RDS_Standby
    ASG["Auto Scaling Group"] --> EC2_1
    ASG --> EC2_2
    CW --> ASG

    style ALB fill:#FF9800,color:#fff
    style RDS_Primary fill:#3F51B5,color:#fff
    style RDS_Standby fill:#3F51B5,color:#fff
    style S3 fill:#4CAF50,color:#fff
    style DDB fill:#4CAF50,color:#fff
```

### Multi-Environment Strategy

```mermaid
graph LR
    subgraph "Single Codebase"
        TF["Terraform<br/>Configuration"]
    end

    subgraph "Workspaces"
        DEV["🟢 dev"]
        STG["🟡 staging"]
        PRD["🔴 production"]
    end

    subgraph "State Files (S3)"
        S1["env:/dev/terraform.tfstate"]
        S2["env:/staging/terraform.tfstate"]
        S3["env:/production/terraform.tfstate"]
    end

    TF --> DEV --> S1
    TF --> STG --> S2
    TF --> PRD --> S3

    style DEV fill:#4CAF50,color:#fff
    style STG fill:#FF9800,color:#fff
    style PRD fill:#F44336,color:#fff
```

---

## 📁 Project Structure

```
.
├── main.tf                         # Root module: orchestrates child modules
├── variables.tf                    # Root input variables
├── outputs.tf                      # Root outputs (ALB DNS, DB endpoint, etc.)
├── providers.tf                    # AWS provider & Terraform version constraints
├── backend.tf                      # S3 remote backend with DynamoDB locking
├── locals.tf                       # Computed values & workspace-aware naming
│
├── environments/                   # Environment-specific configurations
│   ├── dev.tfvars                  # Development: t3.micro, 1 instance, 20GB DB
│   ├── staging.tfvars              # Staging: t3.small, 2 instances, 50GB DB
│   └── production.tfvars           # Production: t3.medium, 3 instances, 100GB DB, Multi-AZ
│
├── modules/                        # Reusable Terraform modules
│   ├── networking/                 # VPC, subnets, gateways, route tables, SGs
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── compute/                    # Launch template, ASG, ALB, CloudWatch alarms
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── database/                   # RDS PostgreSQL, subnet group, parameter group
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── scripts/
│   └── bootstrap-backend.sh        # One-time setup: S3 bucket + DynamoDB table
│
├── .github/workflows/
│   ├── terraform-plan.yml          # PR pipeline: validate, plan, Infracost
│   └── terraform-apply.yml         # Deploy pipeline: auto dev/staging, manual prod
│
├── .gitignore
└── README.md                       # This file
```

---

## ✅ Prerequisites

| Tool | Version | Purpose |
|------|---------|---------|
| [Terraform](https://www.terraform.io/downloads) | >= 1.6.0 | Infrastructure as Code |
| [AWS CLI](https://aws.amazon.com/cli/) | >= 2.0 | AWS API interaction |
| [Git](https://git-scm.com/) | Latest | Version control |
| AWS Account | - | Cloud provider |

### Required AWS Permissions

The IAM user/role needs permissions for:
- **S3**: Create/manage buckets (for state storage)
- **DynamoDB**: Create/manage tables (for state locking)
- **VPC**: Full VPC management (subnets, gateways, route tables)
- **EC2**: Launch templates, ASGs, ALBs, security groups
- **RDS**: Instance management, subnet groups, parameter groups
- **CloudWatch**: Metric alarms

---

## 🚀 Quick Start Guide

### Step 1: Clone the Repository

```bash
git clone <your-repo-url>
cd <project-directory>
```

### Step 2: Configure AWS Credentials

```bash
aws configure
# Enter your AWS Access Key, Secret Key, Region (us-east-1), and output format
```

### Step 3: Bootstrap the Remote Backend

Run the bootstrap script to create the S3 bucket and DynamoDB table:

```bash
chmod +x scripts/bootstrap-backend.sh
./scripts/bootstrap-backend.sh us-east-1
```

This creates:
- **S3 Bucket**: `terraform-multi-env-state-bucket` (versioned, encrypted, private)
- **DynamoDB Table**: `terraform-state-lock` (for state locking)

### Step 4: Initialize Terraform

```bash
terraform init
```

### Step 5: Create Workspaces

```bash
terraform workspace new dev
terraform workspace new staging
terraform workspace new production
```

### Step 6: Deploy to an Environment

```bash
# Select the workspace
terraform workspace select dev

# Review the plan
terraform plan -var-file="environments/dev.tfvars" -var="db_password=YourSecurePassword123!"

# Apply the changes
terraform apply -var-file="environments/dev.tfvars" -var="db_password=YourSecurePassword123!"
```

---

## 🔄 Workspace Management

### Key Commands

| Command | Description |
|---------|-------------|
| `terraform workspace list` | List all workspaces |
| `terraform workspace show` | Show current workspace |
| `terraform workspace select <name>` | Switch to a workspace |
| `terraform workspace new <name>` | Create a new workspace |

### How Workspaces Work

Each workspace maintains **isolated state**. When you switch workspaces, Terraform reads/writes a different state file:

```
S3 Bucket: terraform-multi-env-state-bucket/
├── env:/dev/infrastructure/terraform.tfstate
├── env:/staging/infrastructure/terraform.tfstate
└── env:/production/infrastructure/terraform.tfstate
```

### Dynamic Resource Naming

All resources use `terraform.workspace` in their names to prevent conflicts:

```hcl
locals {
  name_prefix = "${var.project_name}-${terraform.workspace}"
  # Results in: multi-env-infra-dev, multi-env-infra-staging, multi-env-infra-production
}
```

Resources are named like:
- `multi-env-infra-dev-vpc`
- `multi-env-infra-staging-alb`
- `multi-env-infra-production-postgres`

---

## ⚙️ Environment Configuration

### Configuration Differences

| Parameter | Dev | Staging | Production |
|-----------|-----|---------|------------|
| **VPC CIDR** | 10.0.0.0/16 | 10.1.0.0/16 | 10.2.0.0/16 |
| **Instance Type** | t3.micro | t3.small | t3.medium |
| **Instance Count** | 1 | 2 | 3 |
| **DB Instance** | db.t3.micro | db.t3.small | db.t3.medium |
| **DB Storage** | 20 GB | 50 GB | 100 GB |
| **Multi-AZ** | ❌ | ❌ | ✅ |
| **Backup Retention** | 1 day | 7 days | 30 days |
| **Deletion Protection** | ❌ | ❌ | ✅ |
| **Performance Insights** | ❌ | ❌ | ✅ |
| **Detailed Monitoring** | ❌ | ❌ | ✅ |

### Variable Precedence

Terraform evaluates variables in this order (last wins):
1. Default values in `variables.tf`
2. Environment variables (`TF_VAR_*`)
3. `.tfvars` files specified with `-var-file`
4. Command-line flags (`-var`)

---

## 🔁 CI/CD Pipeline

### Pipeline Architecture

```mermaid
graph LR
    subgraph "Pull Request"
        A["PR Created"] --> B["Format Check"]
        B --> C["Validate"]
        C --> D["Plan (all envs)"]
        C --> E["Infracost"]
        D --> F["PR Comment<br/>with Plan"]
        E --> G["PR Comment<br/>with Costs"]
    end

    subgraph "Merge to Main"
        H["Push to main"] --> I["Deploy Dev<br/>(Auto)"]
        I --> J["Deploy Staging<br/>(Auto)"]
        J --> K["Deploy Production<br/>(Manual Approval ⚠️)"]
    end

    style K fill:#F44336,color:#fff
    style I fill:#4CAF50,color:#fff
    style J fill:#FF9800,color:#fff
```

### Workflows

#### 1. `terraform-plan.yml` (Pull Requests)

Triggered on PRs to `main`:
- ✅ **Format Check**: Ensures consistent code style
- ✅ **Validate**: Checks syntax and configuration
- 📋 **Plan**: Generates plan for dev, staging, and production
- 💰 **Infracost**: Posts cost estimation as PR comment

#### 2. `terraform-apply.yml` (Deployments)

Triggered on push to `main` or manual dispatch:
- 🟢 **Dev**: Automatically deployed
- 🟡 **Staging**: Automatically deployed after dev
- 🔴 **Production**: **Requires manual approval** via GitHub Environment protection rules

### Setting Up the Pipeline

#### 1. GitHub Secrets

Add these secrets in **Settings > Secrets and variables > Actions**:

| Secret | Description |
|--------|-------------|
| `AWS_ACCESS_KEY_ID` | AWS access key for deployments |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key for deployments |
| `DB_PASSWORD` | Database master password |
| `INFRACOST_API_KEY` | Infracost API key ([get one free](https://www.infracost.io/)) |

#### 2. GitHub Environments

Create environments in **Settings > Environments**:

1. **dev** - No protection rules
2. **staging** - No protection rules
3. **production** - Add **Required reviewers** (at least 1 approver)

The production environment protection rule creates the **manual approval gate** that prevents accidental deployments.

#### 3. Manual Deployment

Use the **workflow_dispatch** trigger for on-demand deployments:

1. Go to **Actions > Terraform Apply**
2. Click **Run workflow**
3. Select environment and action (apply/destroy)
4. Click **Run workflow**

---

## 🔒 Security Considerations

### State Security

- **Encryption at Rest**: S3 bucket uses AES-256 server-side encryption
- **Public Access Blocked**: All public access to the state bucket is blocked
- **Versioning Enabled**: State file versioning for rollback capability
- **State Locking**: DynamoDB prevents concurrent modifications

### IAM Best Practices

- Use **least privilege** IAM policies for CI/CD credentials
- Rotate access keys regularly
- Consider using **OIDC** for GitHub Actions instead of long-lived credentials:

```yaml
# Example OIDC configuration (recommended for production)
- name: Configure AWS Credentials
  uses: aws-actions/configure-aws-credentials@v4
  with:
    role-to-assume: arn:aws:iam::ACCOUNT_ID:role/GitHubActionsRole
    aws-region: us-east-1
```

### Sensitive Data

- Database passwords are passed via `-var` flag or GitHub Secrets
- No credentials are hardcoded in any `.tf` or `.tfvars` files
- Sensitive outputs are marked with `sensitive = true`

### Network Security

- **Web SG**: Only ports 80/443 from internet (ALB)
- **App SG**: Port 8080 from ALB security group only
- **DB SG**: Port 5432 from app security group only
- **Private subnets**: No direct internet access (via NAT Gateway only)

---

## 💰 Cost Management

### Infracost Integration

The CI/CD pipeline integrates [Infracost](https://www.infracost.io/) to:
- Generate cost estimates for each environment
- Post cost breakdowns as PR comments
- Show cost differences between current and proposed infrastructure

### Getting Started with Infracost

1. Sign up at [infracost.io](https://www.infracost.io/) (free tier available)
2. Get your API key
3. Add `INFRACOST_API_KEY` as a GitHub Secret

### Estimated Monthly Costs

| Environment | Estimated Cost* |
|-------------|----------------|
| Dev | ~$50-80/month |
| Staging | ~$120-180/month |
| Production | ~$300-500/month |

*Costs vary by region and usage patterns.*

---

## 🧹 Cleanup

### Destroy a Specific Environment

```bash
# Select the workspace
terraform workspace select dev

# Destroy all resources
terraform destroy -var-file="environments/dev.tfvars" -var="db_password=YourPassword"
```

### Destroy All Environments

```bash
for env in dev staging production; do
  terraform workspace select $env
  terraform destroy -var-file="environments/$env.tfvars" -var="db_password=YourPassword" -auto-approve
done
```

### Remove Backend Resources

After destroying all infrastructure:

```bash
# Delete the S3 bucket (must be empty)
aws s3 rb s3://terraform-multi-env-state-bucket --force

# Delete the DynamoDB table
aws dynamodb delete-table --table-name terraform-state-lock --region us-east-1
```

---

## 📝 Terraform Outputs

After deployment, view critical resource information:

```bash
# Show all outputs
terraform output

# Show specific output
terraform output alb_dns_name
terraform output db_endpoint
terraform output -json  # JSON format for scripting
```

### Available Outputs

| Output | Description |
|--------|-------------|
| `workspace` | Current workspace name |
| `name_prefix` | Resource naming prefix |
| `vpc_id` | VPC identifier |
| `public_subnet_ids` | Public subnet identifiers |
| `private_subnet_ids` | Private subnet identifiers |
| `alb_dns_name` | ALB DNS name (application URL) |
| `db_endpoint` | RDS connection endpoint |
| `db_port` | RDS port number |
| `db_connection_string` | Full PostgreSQL connection string |

---

## 📚 Design Decisions & Trade-offs

### Why Workspaces Over Separate Directories?

| Approach | Pros | Cons |
|----------|------|------|
| **Workspaces** ✅ | Single codebase, DRY, easy to maintain | All envs share same config structure |
| **Separate Dirs** | Full flexibility per env | Code duplication, drift risk |

We chose **workspaces** because our environments share the same architecture and differ only in sizing/configuration, making workspaces the ideal fit.

### State Isolation Strategy

Each workspace automatically gets an isolated state file in S3. Combined with DynamoDB locking, this prevents:
- **State corruption** from concurrent runs
- **Cross-environment contamination**
- **Accidental resource deletion** in wrong environment

### Module Design

Modules are designed to be:
- **Self-contained**: Each module manages its own resources
- **Configurable**: All sizing/behavior controlled via input variables
- **Environment-aware**: Production-specific features (Multi-AZ, monitoring) enabled via variables

---

## 📄 License

This project is licensed under the MIT License.
