# ============================================
# Security Groups Module — 3 Tier Architecture
# web-tier → app-tier → db-tier
# ============================================

variable "environment"     { type = string }
variable "project_name"    { type = string }
variable "allowed_ssh_cidr" {
  type    = string
  default = "10.0.0.0/8"
}
variable "tags" {
  type    = map(string)
  default = {}
}

locals {
  prefix = "${var.project_name}-${var.environment}"
}

# ---- Web Tier SG (Nginx/Load Balancer) ----
resource "aws_security_group" "web_tier" {
  name        = "${local.prefix}-web-tier-sg"
  description = "Web tier — public facing"
  tags        = merge(var.tags, { Tier = "web" })

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---- App Tier SG (Spring Boot) ----
resource "aws_security_group" "app_tier" {
  name        = "${local.prefix}-app-tier-sg"
  description = "App tier — Spring Boot services"
  tags        = merge(var.tags, { Tier = "app" })

  ingress {
    description = "App port from web tier"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    description = "SSH from bastion only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "Health check port"
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---- DB Tier SG (PostgreSQL) ----
resource "aws_security_group" "db_tier" {
  name        = "${local.prefix}-db-tier-sg"
  description = "DB tier — PostgreSQL only from app tier"
  tags        = merge(var.tags, { Tier = "db" })

  ingress {
    description = "PostgreSQL from app tier only"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    description = "Redis from app tier only"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "web_tier_sg_id" { value = aws_security_group.web_tier.id }
output "app_tier_sg_id" { value = aws_security_group.app_tier.id }
output "db_tier_sg_id"  { value = aws_security_group.db_tier.id }
