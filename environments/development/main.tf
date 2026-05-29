# ============================================
# Staging Environment
# ============================================

locals {
  prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Engineer    = var.engineer_name
    CostCenter  = "development"
  }
}

# ---- S3 Buckets ----
module "configs_bucket" {
  source = "../../modules/s3"

  bucket_name       = "${local.prefix}-configs"
  environment       = var.environment
  enable_versioning = true
  lifecycle_days    = 7
  tags              = local.common_tags
}

module "test_bucket" {
  source = "../../modules/s3"

  bucket_name       = "${local.prefix}-test-data"
  environment       = var.environment
  enable_versioning = false
  lifecycle_days    = 7
  tags              = local.common_tags
}


module "logs_bucket" {
  source = "../../modules/s3"

  bucket_name       = "${local.prefix}-logs"
  environment       = var.environment
  enable_versioning = false
  lifecycle_days    = 7
  tags              = local.common_tags
}

module "artifacts_bucket" {
  source = "../../modules/s3"

  bucket_name       = "${local.prefix}-artifacts"
  environment       = var.environment
  enable_versioning = true
  lifecycle_days    = 7
  tags              = local.common_tags
}

# ---- IAM ----
module "iam" {
  source = "../../modules/iam"

  environment          = var.environment
  project_name         = var.project_name
  config_bucket_arn    = module.configs_bucket.bucket_arn
  logs_bucket_arn      = module.logs_bucket.bucket_arn
  artifacts_bucket_arn = module.artifacts_bucket.bucket_arn
  tags                 = local.common_tags
}

# ---- Secrets ----
module "secrets" {
  source = "../../modules/secrets"

  environment    = var.environment
  project_name   = var.project_name
  db_username    = "appuser"
  db_password    = var.db_password
  db_host        = "staging-postgres.internal"
  db_name        = "appdb_staging"
  redis_password = var.redis_password
  jwt_secret     = var.jwt_secret
  tags           = local.common_tags
}

# ---- Security Groups ----
module "security_groups" {
  source = "../../modules/security_groups"

  environment      = var.environment
  project_name     = var.project_name
  allowed_ssh_cidr = "10.0.0.0/8"
  tags             = local.common_tags
}

# ---- CloudWatch ----
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment     = var.environment
  project_name    = var.project_name
  services        = ["app", "nginx", "worker", "scheduler"]
  retention_days  = 3
  tags            = local.common_tags
}

# ---- Upload initial config to S3 ----
resource "aws_s3_object" "spring_config" {
  bucket = module.configs_bucket.bucket_id
  key    = "application-${var.environment}.properties"

  content = <<-EOT
    spring.application.name=${var.project_name}
    spring.profiles.active=${var.environment}
    server.port=8080
    server.shutdown=graceful

    # Database — loaded from Secrets Manager at runtime
    spring.datasource.url=$\{DB_URL}
    spring.datasource.username=$\{DB_USER}
    spring.datasource.password=$\{DB_PASSWORD}

    # Redis — loaded from Secrets Manager at runtime
    spring.redis.host=$\{REDIS_HOST}
    spring.redis.password=$\{REDIS_PASSWORD}

    # Monitoring
    management.endpoints.web.exposure.include=health,info,metrics,prometheus
    management.endpoint.health.show-details=always

    # Logging
    logging.level.com.${var.project_name}=DEBUG
    logging.pattern.console=%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg%n
  EOT

  tags = local.common_tags
}
