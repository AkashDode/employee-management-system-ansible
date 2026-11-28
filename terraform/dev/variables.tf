#####################################
# AWS REGION
#####################################

variable "aws_region" {
  description = "AWS Region to deploy resources"
  type        = string
  default     = "us-east-1"
}

#####################################
# AVAILABILITY ZONE
#####################################

variable "availability_zone" {
  description = "Availability Zone for EC2"
  type        = string
  default     = "us-east-1a"
}

#####################################
# EC2 INSTANCE TYPE
#####################################

variable "instance_type" {
  description = "EC2 Instance Type"
  type        = string
  default     = "t3.medium"
}

#####################################
# AWS KEY PAIR
#####################################

variable "key_name" {
  description = "AWS Key Pair Name"
  type        = string
}

#####################################
# RDS PASSWORD
#####################################

variable "db_password" {
  description = "RDS MySQL Master Password"
  type        = string
  sensitive   = true
}

#####################################
# MYSQL VERSION
#####################################

variable "mysql_engine_version" {
  description = "AWS Supported MySQL Version"
  type        = string
  default     = "8.0"
}