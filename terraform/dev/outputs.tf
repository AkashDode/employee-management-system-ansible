output "instance_id" {

  value = aws_instance.dev_server.id
}

output "public_ip" {

  value = aws_instance.dev_server.public_ip
}

output "vpc_id" {

  value = aws_vpc.dev_vpc.id
}

output "security_group_id" {

  value = aws_security_group.ems_sg.id
}
output "rds_endpoint" {
  description = "Employee database RDS endpoint"
  value       = aws_db_instance.employee_db.endpoint
}

output "rds_address" {
  value = aws_db_instance.employee_db.address
}

output "rds_port" {
  value = aws_db_instance.employee_db.port
}