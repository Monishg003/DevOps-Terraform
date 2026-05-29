# ============================================
# CloudWatch Module — Log Groups
# ============================================

variable "environment"  { type = string }
variable "project_name" { type = string }
variable "services" {
  type        = list(string)
  description = "List of service names to create log groups for"
  default     = ["app", "nginx", "worker"]
}
variable "retention_days" {
  type    = number
  default = 30
}
variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_cloudwatch_log_group" "services" {
  for_each = toset(var.services)

  name              = "/${var.project_name}/${var.environment}/${each.value}"
  retention_in_days = var.retention_days
  tags              = var.tags
}

output "log_group_names" {
  value = {
    for service, lg in aws_cloudwatch_log_group.services :
    service => lg.name
  }
}
