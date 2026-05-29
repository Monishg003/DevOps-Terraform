#!/bin/bash
# ================================================
# Verify infrastructure was created correctly
# ================================================

ENVIRONMENT="${1:-staging}"
PROJECT="springboot-platform"
PREFIX="${PROJECT}-${ENVIRONMENT}"

ENDPOINT="--endpoint-url=http://localhost:4566"
PROFILE="--profile localstack"

echo "================================================"
echo " Infrastructure Verification: $ENVIRONMENT"
echo "================================================"

PASS=0
FAIL=0

check() {
    local DESC=$1
    local CMD=$2
    if eval "$CMD" > /dev/null 2>&1; then
        echo "✅ $DESC"
        PASS=$((PASS+1))
    else
        echo "❌ $DESC"
        FAIL=$((FAIL+1))
    fi
}

# S3 Buckets
check "S3 configs bucket" \
    "aws s3 ls $ENDPOINT $PROFILE s3://${PREFIX}-configs"
check "S3 logs bucket" \
    "aws s3 ls $ENDPOINT $PROFILE s3://${PREFIX}-logs"
check "S3 artifacts bucket" \
    "aws s3 ls $ENDPOINT $PROFILE s3://${PREFIX}-artifacts"

# S3 Config file uploaded
check "Spring config uploaded to S3" \
    "aws s3 ls $ENDPOINT $PROFILE s3://${PREFIX}-configs/application-${ENVIRONMENT}.properties"

# IAM
check "CI/CD IAM user exists" \
    "aws iam get-user $ENDPOINT $PROFILE \
     --user-name ${PREFIX}-cicd-user"

# Secrets
check "Database secret exists" \
    "aws secretsmanager describe-secret \
     $ENDPOINT $PROFILE \
     --secret-id /${PROJECT}/${ENVIRONMENT}/database"
check "Redis secret exists" \
    "aws secretsmanager describe-secret \
     $ENDPOINT $PROFILE \
     --secret-id /${PROJECT}/${ENVIRONMENT}/redis"
check "JWT secret exists" \
    "aws secretsmanager describe-secret \
     $ENDPOINT $PROFILE \
     --secret-id /${PROJECT}/${ENVIRONMENT}/jwt"

# Security Groups
check "Web tier SG exists" \
    "aws ec2 describe-security-groups \
     $ENDPOINT $PROFILE \
     --filters Name=group-name,Values=${PREFIX}-web-tier-sg"
check "App tier SG exists" \
    "aws ec2 describe-security-groups \
     $ENDPOINT $PROFILE \
     --filters Name=group-name,Values=${PREFIX}-app-tier-sg"
check "DB tier SG exists" \
    "aws ec2 describe-security-groups \
     $ENDPOINT $PROFILE \
     --filters Name=group-name,Values=${PREFIX}-db-tier-sg"

echo ""
echo "================================================"
echo " Results: $PASS passed / $FAIL failed"
echo "================================================"

[ $FAIL -eq 0 ] && exit 0 || exit 1
