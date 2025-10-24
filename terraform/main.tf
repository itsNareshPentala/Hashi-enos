# terraform/ec2/main.tf

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# Get the default VPC
data "aws_vpc" "default" {
  default = true
}

# Get the first available subnet in the default VPC
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Get the most recent Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Security group for the EC2 instance
resource "aws_security_group" "enos_test" {
  name_prefix = "enos-test-"
  description = "Security group for Enos test instance"
  vpc_id      = data.aws_vpc.default.id

  # Allow SSH access (optional, for debugging)
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.instance_name}-sg"
  }
}

# EC2 instance
resource "aws_instance" "test" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  
  # Use the first available subnet
  subnet_id = tolist(data.aws_subnets.default.ids)[0]
  
  # Associate the security group
  vpc_security_group_ids = [aws_security_group.enos_test.id]

  # Add a simple user data script to verify the instance is working
  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              echo "Enos test instance is running!" > /tmp/enos-test.txt
              EOF

  tags = {
    Name        = var.instance_name
    Environment = "test"
    CreatedBy   = "enos"
  }
}