# ============================================
# IAM Module — App Server + CI/CD User
# ============================================

variable "environment"      { type = string }
variable "project_name"     { type = string }
variable "config_bucket_arn"{ type = string }
variable "logs_bucket_arn"  { type = string }
variable "artifacts_bucket_arn" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

locals {
  prefix = "${var.project_name}-${var.environment}"
}

# ---- App Server Role (for EC2/ECS) ----
resource "aws_iam_role" "app_server" {
  name = "${local.prefix}-app-server-role"
  tags = var.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_policy" "app_server" {
  name = "${local.prefix}-app-server-policy"
  tags = var.tags

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3ConfigRead"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.config_bucket_arn,
          "${var.config_bucket_arn}/*"
        ]
      },
      {
        Sid    = "S3LogsWrite"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject"
        ]
        Resource = [
          "${var.logs_bucket_arn}/*"
        ]
      },
      {
        Sid    = "SecretsRead"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "app_server" {
  role       = aws_iam_role.app_server.name
  policy_arn = aws_iam_policy.app_server.arn
}

# ---- CI/CD User (for GitHub Actions) ----
resource "aws_iam_user" "cicd" {
  name = "${local.prefix}-cicd-user"
  tags = var.tags
}

resource "aws_iam_policy" "cicd" {
  name = "${local.prefix}-cicd-policy"
  tags = var.tags

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ArtifactsDeploy"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = [
          var.artifacts_bucket_arn,
          "${var.artifacts_bucket_arn}/*"
        ]
      },
      {
        Sid    = "ConfigUpdate"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject"
        ]
        Resource = [
          "${var.config_bucket_arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_user_policy_attachment" "cicd" {
  user       = aws_iam_user.cicd.name
  policy_arn = aws_iam_policy.cicd.arn
}

output "app_server_role_arn" {
  value = aws_iam_role.app_server.arn
}
output "cicd_user_name" {
  value = aws_iam_user.cicd.name
}
output "cicd_user_arn" {
  value = aws_iam_user.cicd.arn
}
