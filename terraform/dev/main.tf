###############################
# LATEST AMAZON LINUX AMI
###############################

data "aws_ami" "amazon_linux" {

  most_recent = true

  owners = ["amazon"]

  filter {

    name = "name"

    values = [
      "al2023-ami-*"
    ]

  }
}

###############################
# VPC
###############################

resource "aws_vpc" "dev_vpc" {

  cidr_block = "10.0.0.0/16"

  tags = {

    Name = "ems-dev-vpc"

  }
}

###############################
# PUBLIC SUBNET
###############################

resource "aws_subnet" "public_subnet" {

  vpc_id = aws_vpc.dev_vpc.id

  cidr_block = "10.0.1.0/24"

  availability_zone = var.availability_zone

  map_public_ip_on_launch = true

  tags = {

    Name = "ems-dev-public-subnet"

  }
}

###############################
# INTERNET GATEWAY
###############################

resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.dev_vpc.id

  tags = {

    Name = "ems-dev-igw"

  }
}

###############################
# PUBLIC ROUTE TABLE
###############################

resource "aws_route_table" "public_rt" {

  vpc_id = aws_vpc.dev_vpc.id

  tags = {

    Name = "ems-dev-public-rt"

  }
}

resource "aws_route" "internet_access" {

  route_table_id = aws_route_table.public_rt.id

  destination_cidr_block = "0.0.0.0/0"

  gateway_id = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {

  subnet_id = aws_subnet.public_subnet.id

  route_table_id = aws_route_table.public_rt.id
}

###############################
# SECURITY GROUP
###############################

resource "aws_security_group" "ems_sg" {

  name = "ems-dev-sg"

  vpc_id = aws_vpc.dev_vpc.id

  ingress {

    description = "SSH"

    from_port = 22

    to_port = 22

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {

    description = "Tomcat"

    from_port = 8080

    to_port = 8080

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {

    description = "Jenkins"

    from_port = 8081

    to_port = 8081

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {

    description = "SonarQube"

    from_port = 9000

    to_port = 9000

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {

    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {

    Name = "ems-dev-sg"

  }
}

###############################
# EC2
###############################

resource "aws_instance" "dev_server" {

  ami = data.aws_ami.amazon_linux.id

  instance_type = var.instance_type

  subnet_id = aws_subnet.public_subnet.id

  vpc_security_group_ids = [
    aws_security_group.ems_sg.id
  ]

  key_name = var.key_name

  user_data = file("${path.module}/userdata.sh")

  tags = {

    Name = "employee-management-system-dev"

    Environment = "DEV"

  }
}