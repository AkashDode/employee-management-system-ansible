#!/bin/bash

dnf update -y

dnf install java-21-amazon-corretto -y

dnf install docker -y

systemctl enable docker

systemctl start docker

usermod -aG docker ec2-user

echo "Employee Management System DEV Environment Ready" > /home/ec2-user/setup.txt