#create a VPC & connection
resource "aws_vpc" "myVPC" {
  cidr_block       = var.vpc_cidr
  enable_dns_hostnames = true

  tags = var.vpc_tag
}

#create a IGW & connection
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id

  tags = var.igw_tag
}

resource "aws_subnet" "myPubSN" {
  vpc_id     = aws_vpc.myVPC.id
  cidr_block = var.myPubSN_cidr

  tags = var.mypubSN_tag
}

# create a RouteTable 
resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }
  tags = {
    Name = "myPubRT"
  }
}

resource "aws_route_table_association" "myPubRTassoc" {
  subnet_id      = aws_subnet.myPubSN.id
  route_table_id = aws_route_table.myPubRT.id
}

# create a Security Group
resource "aws_security_group" "mySG" {
  name        = "mySG"
  description = "Allow 80/tcp inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.myVPC.id

  tags = {
    Name = "mySG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "mySG_IN_80" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = -1
}

resource "aws_vpc_security_group_egress_rule" "mySG_OUT_ALL" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" 
}

# create AMI
data "aws_ami" "myAMI" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }
  owners = ["137112412989"] 
}

# create EC2 
# aws_key_pair
resource "aws_key_pair" "developer" {
  key_name   = "developer-key"
  public_key = file("~/.ssh/id_ed25519.pub")
}

resource "aws_instance" "myDevEC2" {
  ami           = data.aws_ami.myAMI.id
  instance_type = "t3.micro"
  subnet_id = aws_subnet.myPubSN.id
  vpc_security_group_ids = [aws_security_group.mySG.id]
  key_name = "developer-key"
  associate_public_ip_address = true
  user_data_replace_on_change = true
  user_data = file("user_data.sh")
  tags = {
    Name = "myDevEC2"
  }

  #provisioner
  # * self.public_ip
  # * templatefile(path, vars)
  provisioner "local-exec" {
    command = templatefile("config.tftpl", {
      hostname = self.public_ip,
      user= "ec2-user"
      identityfile = "~/.ssh/id_ed25519"
    })
    interpreter = [ "bash", "-c" ]
  }
}
