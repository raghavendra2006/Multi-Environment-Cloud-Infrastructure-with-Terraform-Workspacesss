#!/bin/bash
# =============================================================================
# Bootstrap Script - Create Remote State Backend
# =============================================================================
# This script creates the S3 bucket and DynamoDB table required for
# Terraform remote state management. Run this ONCE before `terraform init`.
#
# Usage: ./scripts/bootstrap-backend.sh [region]
#
# Prerequisites:
#   - AWS CLI configured with appropriate credentials
#   - Sufficient IAM permissions to create S3 buckets and DynamoDB tables
# =============================================================================

set -euo pipefail

# Configuration
BUCKET_NAME="terraform-multi-env-state-bucket"
DYNAMODB_TABLE="terraform-state-lock"
REGION="${1:-us-east-1}"

echo "============================================="
echo "  Terraform Backend Bootstrap Script"
echo "============================================="
echo ""
echo "  Bucket:    $BUCKET_NAME"
echo "  DynamoDB:  $DYNAMODB_TABLE"
echo "  Region:    $REGION"
echo ""

# -----------------------------------------------
# Create S3 Bucket for State Storage
# -----------------------------------------------
echo "[1/5] Creating S3 bucket: $BUCKET_NAME"

if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
    echo "  ✓ Bucket already exists, skipping creation."
else
    aws s3api create-bucket \
        --bucket "$BUCKET_NAME" \
        --region "$REGION" \
        $([ "$REGION" != "us-east-1" ] && echo "--create-bucket-configuration LocationConstraint=$REGION")
    echo "  ✓ Bucket created successfully."
fi

# -----------------------------------------------
# Enable Versioning
# -----------------------------------------------
echo "[2/5] Enabling versioning on bucket..."

aws s3api put-bucket-versioning \
    --bucket "$BUCKET_NAME" \
    --versioning-configuration Status=Enabled

echo "  ✓ Versioning enabled."

# -----------------------------------------------
# Enable Server-Side Encryption
# -----------------------------------------------
echo "[3/5] Enabling server-side encryption..."

aws s3api put-bucket-encryption \
    --bucket "$BUCKET_NAME" \
    --server-side-encryption-configuration '{
        "Rules": [
            {
                "ApplyServerSideEncryptionByDefault": {
                    "SSEAlgorithm": "AES256"
                },
                "BucketKeyEnabled": true
            }
        ]
    }'

echo "  ✓ Encryption enabled (AES-256)."

# -----------------------------------------------
# Block Public Access
# -----------------------------------------------
echo "[4/5] Blocking all public access..."

aws s3api put-public-access-block \
    --bucket "$BUCKET_NAME" \
    --public-access-block-configuration '{
        "BlockPublicAcls": true,
        "IgnorePublicAcls": true,
        "BlockPublicPolicy": true,
        "RestrictPublicBuckets": true
    }'

echo "  ✓ Public access blocked."

# -----------------------------------------------
# Create DynamoDB Table for State Locking
# -----------------------------------------------
echo "[5/5] Creating DynamoDB table: $DYNAMODB_TABLE"

if aws dynamodb describe-table --table-name "$DYNAMODB_TABLE" --region "$REGION" 2>/dev/null; then
    echo "  ✓ DynamoDB table already exists, skipping creation."
else
    aws dynamodb create-table \
        --table-name "$DYNAMODB_TABLE" \
        --attribute-definitions AttributeName=LockID,AttributeType=S \
        --key-schema AttributeName=LockID,KeyType=HASH \
        --billing-mode PAY_PER_REQUEST \
        --region "$REGION" \
        --tags Key=Project,Value=multi-env-infra Key=ManagedBy,Value=bootstrap-script

    echo "  Waiting for table to become active..."
    aws dynamodb wait table-exists --table-name "$DYNAMODB_TABLE" --region "$REGION"
    echo "  ✓ DynamoDB table created successfully."
fi

echo ""
echo "============================================="
echo "  Bootstrap Complete!"
echo "============================================="
echo ""
echo "  Next steps:"
echo "  1. cd to your Terraform project directory"
echo "  2. Run: terraform init"
echo "  3. Create workspaces:"
echo "     terraform workspace new dev"
echo "     terraform workspace new staging"
echo "     terraform workspace new production"
echo "  4. Deploy to a workspace:"
echo "     terraform workspace select dev"
echo "     terraform plan -var-file=\"environments/dev.tfvars\""
echo "     terraform apply -var-file=\"environments/dev.tfvars\""
echo ""
