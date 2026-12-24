###  흐름 순서  ###
# vpc 모듈 output → dev/main.tf (module.myvpc.vpc_id) → ec2 모듈 variable (var.vpc_id) 
##################
# SG 생성 
resource "aws_security_group" "mySG" {
  name        = "mySG"
  description = "Allow 80,22/tcp inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id

  tags = var.mySG_tag
}

resource "aws_vpc_security_group_ingress_rule" "mySG_in_22" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "mySG_in_80" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}
resource "aws_vpc_security_group_egress_rule" "mySG_out_all" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" 

}

# EC2 생성
# *AMI
data "aws_ami" "myAMI" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"] 
}

resource "aws_instance" "myEC2" {
  ami           = data.aws_ami.myAMI.id
  instance_type = "t3.micro"
  subnet_id     = var.subnet_id
  key_name      = "mykeypair"
  user_data     = file("${path.module}/user_data.sh")
  vpc_security_group_ids = [aws_security_group.mySG.id]
  tags          = var.myEC2_tag
}

# *subnet_id
# *key_name
# *user_data