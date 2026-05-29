variable "aws_region"    {
  type    = string
  default = "us-east-1"
}
variable "environment"   {
  type    = string
  default = "staging"
}
variable "project_name"  {
  type    = string
  default = "springboot-platform"
}
variable "engineer_name" {
  type    = string
  default = "Monish"
}
variable "db_password" {
  type      = string
  sensitive = true
}
variable "redis_password" {
  type      = string
  sensitive = true
}
variable "jwt_secret" {
  type      = string
  sensitive = true
}
