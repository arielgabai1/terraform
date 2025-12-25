resource "aws_security_group" "tf-dynamic-alb-sg" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = aws_vpc.tf-dynamic.id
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
    Name = "${var.project_name}-alb-sg"
  }
}

resource "aws_security_group" "tf-dynamic-ec2-sg" {
  name        = "${var.project_name}-ec2-sg"
  description = "Security group for EC2 instances"
  vpc_id      = aws_vpc.tf-dynamic.id
  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description     = "App port from ALB"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.tf-dynamic-alb-sg.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

locals {
  user_data = <<-EOF
    #!/bin/bash
    sudo apt update -y && sudo apt install -y docker.io
    sudo docker run -d -p ${var.app_port}:${var.app_port} --restart always adongy/hostname-docker
  EOF
}

resource "aws_instance" "tf-dynamic-instance-1" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.tf-dynamic-subnet-1.id
  vpc_security_group_ids = [aws_security_group.tf-dynamic-ec2-sg.id]
  user_data              = local.user_data
  tags = {
    Name = "${var.project_name}-instance-1"
  }
}

resource "aws_instance" "tf-dynamic-instance-2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.tf-dynamic-subnet-2.id
  vpc_security_group_ids = [aws_security_group.tf-dynamic-ec2-sg.id]
  user_data              = local.user_data
  tags = {
    Name = "${var.project_name}-instance-2"
  }
}

resource "aws_lb" "tf-dynamic-alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.tf-dynamic-alb-sg.id]
  subnets            = [aws_subnet.tf-dynamic-subnet-1.id, aws_subnet.tf-dynamic-subnet-2.id]
  tags = {
    Name = "${var.project_name}-alb"
  }
}

resource "aws_lb_target_group" "tf-dynamic-tg" {
  name     = "${var.project_name}-target-group"
  port     = var.app_port
  protocol = "HTTP"
  vpc_id   = aws_vpc.tf-dynamic.id
  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/"
    protocol            = "HTTP"
    port                = tostring(var.app_port)
  }
  tags = {
    Name = "${var.project_name}-tg"
  }
}

resource "aws_lb_target_group_attachment" "tf-dynamic-instance-1" {
  target_group_arn = aws_lb_target_group.tf-dynamic-tg.arn
  target_id        = aws_instance.tf-dynamic-instance-1.id
  port             = var.app_port
}

resource "aws_lb_target_group_attachment" "tf-dynamic-instance-2" {
  target_group_arn = aws_lb_target_group.tf-dynamic-tg.arn
  target_id        = aws_instance.tf-dynamic-instance-2.id
  port             = var.app_port
}

resource "aws_lb_listener" "tf-dynamic-listener" {
  load_balancer_arn = aws_lb.tf-dynamic-alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tf-dynamic-tg.arn
  }
}

output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = aws_lb.tf-dynamic-alb.dns_name
}