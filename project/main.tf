resource "aws_instance" "ec2_instance"{
    ami = "000cd1b17e4e62251"
    instance_type = "t2.micro"

    tags = {
        Name = "Instance"
    }
}


resource "aws_vpc" "my_vpc" {
  cidr_block = "172.16.10.0/24"

  tags = {
    Name = "amazon-project"
  }
}

resource "aws_subnet" "my_subnet" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "172.16.10.0/24"
    availability_zone = "us-east-1a"

    tags = {
        Name = "vpc_subnet"
    }
  }


resource "aws_autoscaling_group" "instance_scaling" {
    min_size = 1
    max_size = 3
    desired_capacity = 1

  }


  resource "aws_launch_configuration" "naz_config" {
    name_prefix = "aws_launch_config"
    image_id = "000cd1b17e4e62251"
    instance_type   = "t2.micro"                     # EC2 instance type
    security_groups = "instance-sg"
    user_data       = file("user-data.sh")           # Startup script (optional)

  }


resource "aws_lb" "project_load_balancer" {
   name = "amazon_project"
   internal = false 
   load_balancer_type = "application"
   security_groups = "project-lb-sg"


  }


# -----------------------------
# Security Groups
# -----------------------------


# Load Balancer SG

resource "aws_security_group" "lb_sg" {
  name        = "project-lb-sg"
  description = "Allow HTTP access from the internet"
  vpc_id      = aws_vpc.my_vpc.id

  ingress {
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
}

# EC2 Instance SG (for instances in ASG)


resource "aws_security_group" "instance_sg" {
  name        = "instance-sg"
  description = "Allow traffic from ALB"
  vpc_id      = aws_vpc.my_vpc.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.lb_sg.id] # only from ALB
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

