output "environment" {
  value = var.environment
}

output "s3_buckets" {
  value = {
    configs   = module.configs_bucket.bucket_name
    logs      = module.logs_bucket.bucket_name
    artifacts = module.artifacts_bucket.bucket_name
  }
}

output "iam" {
  value = {
    app_server_role = module.iam.app_server_role_arn
    cicd_user       = module.iam.cicd_user_name
  }
}

output "security_groups" {
  value = {
    web_tier = module.security_groups.web_tier_sg_id
    app_tier = module.security_groups.app_tier_sg_id
    db_tier  = module.security_groups.db_tier_sg_id
  }
}

output "cloudwatch_log_groups" {
  value = module.cloudwatch.log_group_names
}

output "secret_prefix" {
  value       = module.secrets.secret_prefix
  description = "Prefix for all secrets in this environment"
}

output "infrastructure_summary" {
  value = {
    environment  = var.environment
    project      = var.project_name
    engineer     = var.engineer_name
    total_secrets = 3
    total_buckets = 3
    total_sgs     = 3
  }
}
