variable "aws_region" {

  type = string
}

variable "availability_zone" {

  type = string
}

variable "instance_type" {

  type = string
}

variable "key_name" {

  type = string
}
variable "db_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "mysql_engine_version" {
  description = "AWS-supported MySQL engine version"
  type        = string
}