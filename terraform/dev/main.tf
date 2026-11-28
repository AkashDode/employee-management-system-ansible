#####################################
# AMAZON LINUX 2023 AMI
#####################################

data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*"]
  }
}

#####################################
# VPC
#####################################

resource "aws_vpc" "dev_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "ems-dev-vpc"
  }
}

#####################################
# PUBLIC SUBNET
#####################################

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.dev_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "ems-dev-public-subnet"
  }
}

#####################################
# INTERNET GATEWAY
#####################################

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.dev_vpc.id

  tags = {
    Name = "ems-dev-igw"
  }
}

#####################################
# ROUTE TABLE
#####################################

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.dev_vpc.id

  tags = {
    Name = "ems-dev-public-rt"
  }
}

resource "aws_route" "internet_access" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

#####################################
# APPLICATION SECURITY GROUP
#####################################

resource "aws_security_group" "ems_sg" {
  name        = "ems-dev-sg"
  description = "EMS Application Security Group"
  vpc_id      = aws_vpc.dev_vpc.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Tomcat"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Jenkins"
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SonarQube"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ems-dev-sg"
  }
}

#####################################
# JENKINS SERVER
#####################################

resource "aws_instance" "jenkins_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.ems_sg.id]

  key_name = var.key_name

  user_data = file("${path.module}/userdata.sh")

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name        = "ems-jenkins-server"
    Environment = "DEV"
    Role        = "Jenkins"
  }
}

#####################################
# APPLICATION SERVER
#####################################

resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.ems_sg.id]

  key_name = var.key_name

  user_data = file("${path.module}/userdata.sh")

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name        = "ems-app-server"
    Environment = "DEV"
    Role        = "Tomcat"
  }
}

#####################################
# PRIVATE DB SUBNET 1
#####################################

resource "aws_subnet" "private_db_1" {
  vpc_id                  = aws_vpc.dev_vpc.id
  cidr_block              = "10.0.10.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false

  tags = {
    Name        = "ems-dev-private-db-1"
    Environment = "DEV"
  }
}

#####################################
# PRIVATE DB SUBNET 2
#####################################

resource "aws_subnet" "private_db_2" {
  vpc_id                  = aws_vpc.dev_vpc.id
  cidr_block              = "10.0.11.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = false

  tags = {
    Name        = "ems-dev-private-db-2"
    Environment = "DEV"
  }
}

#####################################
# RDS SECURITY GROUP
#####################################

resource "aws_security_group" "rds_sg" {
  name        = "ems-dev-rds-sg"
  description = "Allow MySQL Access From EC2"
  vpc_id      = aws_vpc.dev_vpc.id

  ingress {
    description     = "MySQL Access"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ems_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ems-dev-rds-sg"
  }
}

#####################################
# RDS SUBNET GROUP
#####################################

resource "aws_db_subnet_group" "mysql_subnet_group" {
  name = "ems-dev-mysql-subnet-group"

  subnet_ids = [
    aws_subnet.private_db_1.id,
    aws_subnet.private_db_2.id
  ]

  tags = {
    Name = "ems-dev-mysql-subnet-group"
  }
}

#####################################
# MYSQL RDS
#####################################

resource "aws_db_instance" "employee_db" {
  identifier = "ems-dev-mysql"

  engine         = "mysql"
  engine_version = var.mysql_engine_version
  instance_class = "db.t3.micro"

  allocated_storage     = 20
  max_allocated_storage = 20

  storage_type = "gp3"

  storage_encrypted = true

  db_name  = "employee_db"
  username = "dbadmin"
  password = var.db_password

  port = 3306

  db_subnet_group_name = aws_db_subnet_group.mysql_subnet_group.name

  vpc_security_group_ids = [
    aws_security_group.rds_sg.id
  ]

  publicly_accessible = false

  multi_az = false

  backup_retention_period = 1

  auto_minor_version_upgrade = true

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name        = "ems-dev-mysql"
    Environment = "DEV"
  }
}