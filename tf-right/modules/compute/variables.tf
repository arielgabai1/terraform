variable "project_name" {
  description = "Project name"
  type = string
}

variable "vpc_id" {
  description = "VPC ID where resources will be created"
  type = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for instances and load balancer"
  type = list(string)
}

variable "instance_count" {
  description = "Number of EC2 instances to create"
  type = number
  default = 2
}

variable "ami_id" {
  description = "AMI ID for EC2 instances"
  type = string
}

variable "instance_type" {
  description = "Instance type for EC2"
  type = string
  default = "t2.micro"
}

variable "app_port" {
  description = "Application port"
  type = number
  default = 3000
}
