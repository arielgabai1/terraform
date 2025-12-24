resource "aws_security_group" "tf-easy-alb-sg" {
  name        = "tf-easy-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = aws_vpc.tf-easy.id
  ingress {
    description = "HTTP from anywhere"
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
    Name = "tf-easy-alb-sg"
  }
}
resource "aws_security_group" "tf-easy-ec2-sg" {
  name        = "tf-easy-ec2-sg"
  description = "Security group for EC2 instances"
  vpc_id      = aws_vpc.tf-easy.id
  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description     = "App port from ALB"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.tf-easy-alb-sg.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "tf-easy-ec2-sg"
  }
}
locals {
  user_data = <<-EOF
    #!/bin/bash
    sudo apt update -y && sudo apt install -y docker.io
    sudo docker run -d -p 3000:3000 --restart always adongy/hostname-docker
  EOF
}
resource "aws_instance" "tf-easy-instance-1" {
  ami                    = "ami-02b8269d5e85954ef"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.tf-easy-subnet-1.id
  vpc_security_group_ids = [aws_security_group.tf-easy-ec2-sg.id]
  user_data              = local.user_data
  tags = {
    Name = "tf-easy-instance-1"
  }
}
resource "aws_instance" "tf-easy-instance-2" {
  ami                    = "ami-02b8269d5e85954ef"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.tf-easy-subnet-2.id
  vpc_security_group_ids = [aws_security_group.tf-easy-ec2-sg.id]
  user_data              = local.user_data
  tags = {
    Name = "tf-easy-instance-2"
  }
}
resource "aws_lb" "tf-easy-alb" {
  name               = "tf-easy-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.tf-easy-alb-sg.id]
  subnets            = [aws_subnet.tf-easy-subnet-1.id, aws_subnet.tf-easy-subnet-2.id]
  tags = {
    Name = "tf-easy-alb"
  }
}
resource "aws_lb_target_group" "tf-easy-tg" {
  name     = "tf-easy-target-group"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = aws_vpc.tf-easy.id
  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/"
    protocol            = "HTTP"
    port                = "3000"
  }
  tags = {
    Name = "tf-easy-tg"
  }
}
resource "aws_lb_target_group_attachment" "tf-easy-instance-1" {
  target_group_arn = aws_lb_target_group.tf-easy-tg.arn
  target_id        = aws_instance.tf-easy-instance-1.id
  port             = 3000
}
resource "aws_lb_target_group_attachment" "tf-easy-instance-2" {
  target_group_arn = aws_lb_target_group.tf-easy-tg.arn
  target_id        = aws_instance.tf-easy-instance-2.id
  port             = 3000
}
resource "aws_lb_listener" "tf-easy-listener" {
  load_balancer_arn = aws_lb.tf-easy-alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tf-easy-tg.arn
  }
}
output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = aws_lb.tf-easy-alb.dns_name
}