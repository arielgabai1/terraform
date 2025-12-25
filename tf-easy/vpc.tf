resource "aws_vpc" "tf-easy" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "tf-easy-vpc"
  }
}
resource "aws_internet_gateway" "tf-easy-igw" {
  vpc_id = aws_vpc.tf-easy.id
  tags = {
    Name = "tf-easy-igw"
  }
}
resource "aws_subnet" "tf-easy-subnet-1" {
  vpc_id                  = aws_vpc.tf-easy.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "tf-easy-subnet-1"
  }
}
resource "aws_subnet" "tf-easy-subnet-2" {
  vpc_id                  = aws_vpc.tf-easy.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true
  tags = {
    Name = "tf-easy-subnet-2"
  }
}
resource "aws_route_table" "tf-easy-public-rt" {
  vpc_id = aws_vpc.tf-easy.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tf-easy-igw.id
  }
  tags = {
    Name = "tf-easy-public-rt"
  }
}
resource "aws_route_table_association" "tf-easy-subnet-1-rt" {
  subnet_id      = aws_subnet.tf-easy-subnet-1.id
  route_table_id = aws_route_table.tf-easy-public-rt.id
}
resource "aws_route_table_association" "tf-easy-subnet-2-rt" {
  subnet_id      = aws_subnet.tf-easy-subnet-2.id
  route_table_id = aws_route_table.tf-easy-public-rt.id
}