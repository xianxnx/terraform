## VPC 생성 ##
resource "aws_vpc" "rianVPC" {
  cidr_block       = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "rianVPC"
  }
}

## IGW 생성 ##
resource "aws_internet_gateway" "rianIGW" {
  vpc_id = aws_vpc.rianVPC.id

  tags = { Name = "${var.name}IGW" }
}

## Subnet 생성 ##
# count = 2 => public[0], public[1] 두 개가 생성됨
resource "aws_subnet" "public" {
  count = length(var.public_cidrs)

  vpc_id                  = aws_vpc.rianVPC.id
  cidr_block              = var.public_cidrs[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true

  tags = { Name = "${var.name}-PublicSubnet-${count.index + 1}" }
}

resource "aws_subnet" "private" {
  count = length(var.private_cidrs)

  vpc_id            = aws_vpc.rianVPC.id
  cidr_block        = var.private_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = { Name = "${var.name}-PrivateSubnet-${count.index + 1}" }
}

## NAT Gateway 생성 - Private Subnet 연결 ## 
resource "aws_eip" "nat" {
  domain = "vpc"
  tags = { Name = "${var.name}-eip" }
}

resource "aws_nat_gateway" "rianNATGW" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags       = { Name = "${var.name}-nat" }
  depends_on = [aws_internet_gateway.rianIGW]
}

## Routing Table 생성 ##
resource "aws_route_table" "publicRT" {
  vpc_id = aws_vpc.rianVPC.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.rianIGW.id
  }
  tags = { Name = "${var.name}-public-rt" }
}

resource "aws_route_table" "privateRT" {
  vpc_id = aws_vpc.rianVPC.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.rianNATGW.id
  }
  tags = { Name = "${var.name}-private-rt" }
}

resource "aws_route_table_association" "publicRTAsso" {
  count = length(var.public_cidrs)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.publicRT.id
}

resource "aws_route_table_association" "privateRTAsso" {
  count = length(var.private_cidrs)

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.privateRT.id
}