variable "project_name" {
  description = "Project name for tagging"
  type        = string
}

variable "subnet_count" {
  description = "Number of subnets to create"
  type        = number
  validation {
    condition     = var.subnet_count > 0 && var.subnet_count <= 3
    error_message = "Subnet count must be between 1 and 3."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "Must be a valid IPv4 CIDR block."
  }
}
