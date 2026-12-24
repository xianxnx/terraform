# VPC
resource "aws_vpc" "rianVPC" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"
  tags = var.rianVPC_tag
}

# IGW 생성 및 연결
resource "aws_internet_gateway" "rianIGW" {
  vpc_id = aws_vpc.rianVPC.id
  tags = var.rianIGW_tag
}

# Subnet 생성
resource "aws_subnet" "rianPubSN" {
  vpc_id     = aws_vpc.rianVPC.id
  cidr_block = var.PubSN_cidr
  map_public_ip_on_launch = true
  tags = var.PubSN_tag
}

# Routing Table 생성 및 연결
resource "aws_route_table" "rianPubRT" {
  vpc_id = aws_vpc.rianVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.rianIGW.id
  }
  tags = var.rianPubRT_tag
}
resource "aws_route_table_association" "rianPubRTAsso" {
  subnet_id      = aws_subnet.rianPubSN.id
  route_table_id = aws_route_table.rianPubRT.id
}
