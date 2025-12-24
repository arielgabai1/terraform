resource "aws_vpc" "tf-dynamic" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_internet_gateway" "tf-dynamic-igw" {
  vpc_id = aws_vpc.tf-dynamic.id
  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_subnet" "tf-dynamic-subnet-1" {
  vpc_id                  = aws_vpc.tf-dynamic.id
  cidr_block              = var.public_subnet_cidrs[0]
  availability_zone       = var.availability_zones[0]
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.project_name}-subnet-1"
  }
}

resource "aws_subnet" "tf-dynamic-subnet-2" {
  vpc_id                  = aws_vpc.tf-dynamic.id
  cidr_block              = var.public_subnet_cidrs[1]
  availability_zone       = var.availability_zones[1]
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.project_name}-subnet-2"
  }
}

resource "aws_route_table" "tf-dynamic-public-rt" {
  vpc_id = aws_vpc.tf-dynamic.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tf-dynamic-igw.id
  }
  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "tf-dynamic-subnet-1-rt" {
  subnet_id      = aws_subnet.tf-dynamic-subnet-1.id
  route_table_id = aws_route_table.tf-dynamic-public-rt.id
}

resource "aws_route_table_association" "tf-dynamic-subnet-2-rt" {
  subnet_id      = aws_subnet.tf-dynamic-subnet-2.id
  route_table_id = aws_route_table.tf-dynamic-public-rt.id
}