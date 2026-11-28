#####################################
# JENKINS SERVER
#####################################

output "jenkins_instance_id" {
  value = aws_instance.jenkins_server.id
}

output "jenkins_public_ip" {
  value = aws_instance.jenkins_server.public_ip
}

#####################################
# APP SERVER
#####################################

output "app_instance_id" {
  value = aws_instance.app_server.id
}

output "app_public_ip" {
  value = aws_instance.app_server.public_ip
}

#####################################
# VPC OUTPUTS
#####################################

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.dev_vpc.id
}

output "security_group_id" {
  description = "Application Security Group ID"
  value       = aws_security_group.ems_sg.id
}

#####################################
# RDS OUTPUTS
#####################################

output "rds_endpoint" {
  description = "Employee Database RDS Endpoint"
  value       = aws_db_instance.employee_db.endpoint
}

output "rds_address" {
  description = "RDS Address"
  value       = aws_db_instance.employee_db.address
}

output "rds_port" {
  description = "RDS Port"
  value       = aws_db_instance.employee_db.port
}

output "database_name" {
  description = "Database Name"
  value       = aws_db_instance.employee_db.db_name
}

output "database_username" {
  description = "Database Username"
  value       = aws_db_instance.employee_db.username
  sensitive   = true
}
output "jenkins_server_ip" {
  value = aws_instance.jenkins_server.public_ip
}

output "app_server_ip" {
  value = aws_instance.app_server.public_ip
}