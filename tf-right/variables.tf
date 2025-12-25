variable "aws_region" {
  description = "AWS Region"
  type = string
  default = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type = string
  default = "tf-right"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type = string
  default = "10.0.0.0/16"
}

variable "subnet_count" {
  description = "Number of subnets to create"
  type = number
}

variable "instance_count" {
  description = "Number of EC2 instances to create"
  type = number
}

variable "ami_id" {
  description = "AMI ID for EC2 instances"
  type = string
}

variable "app_port" {
  description = "Application port"
  type = number
  default = 3000
}
