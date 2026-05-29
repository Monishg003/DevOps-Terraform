# ============================================
# Secrets Manager Module
# ============================================

variable "environment"   { type = string }
variable "project_name"  { type = string }
variable "db_username"   { type = string }
variable "db_password"   {
  type      = string
  sensitive = true
}
variable "db_host"       { type = string }
variable "db_name"       { type = string }
variable "redis_password" {
  type      = string
  sensitive = true
}
variable "jwt_secret" {
  type      = string
  sensitive = true
}
variable "tags" {
  type    = map(string)
  default = {}
}

locals {
  secret_prefix = "/${var.project_name}/${var.environment}"
}

# ---- Database Credentials ----
resource "aws_secretsmanager_secret" "database" {
  name                    = "${local.secret_prefix}/database"
  description             = "Database credentials for ${var.environment}"
  recovery_window_in_days = 0
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "database" {
  secret_id = aws_secretsmanager_secret.database.id
  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
    host     = var.db_host
    port     = "5432"
    dbname   = var.db_name
    url = "jdbc:postgresql://${var.db_host}:5432/${var.db_name}"
  })
}

# ---- Redis Password ----
resource "aws_secretsmanager_secret" "redis" {
  name                    = "${local.secret_prefix}/redis"
  description             = "Redis credentials for ${var.environment}"
  recovery_window_in_days = 0
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "redis" {
  secret_id = aws_secretsmanager_secret.redis.id
  secret_string = jsonencode({
    password = var.redis_password
    host     = "redis.${var.environment}.internal"
    port     = "6379"
  })
}

# ---- JWT Secret ----
resource "aws_secretsmanager_secret" "jwt" {
  name                    = "${local.secret_prefix}/jwt"
  description             = "JWT secret for ${var.environment}"
  recovery_window_in_days = 0
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "jwt" {
  secret_id = aws_secretsmanager_secret.jwt.id
  secret_string = jsonencode({
    secret     = var.jwt_secret
    expiration = var.environment == "production" ? "3600" : "86400"
    algorithm  = "HS256"
  })
}

output "database_secret_arn" {
  value     = aws_secretsmanager_secret.database.arn
  sensitive = true
}
output "redis_secret_arn" {
  value     = aws_secretsmanager_secret.redis.arn
  sensitive = true
}
output "jwt_secret_arn" {
  value     = aws_secretsmanager_secret.jwt.arn
  sensitive = true
}
output "secret_prefix" {
  value = local.secret_prefix
}
