################################
#0. Basic Infra
# default VPC, subnet(public) 
# 1) Default VPC
data "aws_vpc" "default" {
  default = true
}
# 2) Default Subnet
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
################################
# 1. TG + ALB
# 1-[1] TG
# * Security Group
resource "aws_security_group" "mySG_TG" {
  name        = "mySG_TG"
  description = "Allow 80/tcp inbound traffic and all outbound traffic"
  vpc_id      = data.aws_vpc.default.id

  tags = var.mySG_TG_tag
}

resource "aws_vpc_security_group_ingress_rule" "mySG_TG_80" {
  security_group_id = aws_security_group.mySG_TG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = var.http_port
  to_port           = var.http_port
  ip_protocol       = "tcp"
  tags =var.mySG_TG_80_tag
}

resource "aws_vpc_security_group_egress_rule" "mySG_TG_ALL" {
  security_group_id = aws_security_group.mySG_TG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
  tags = var.mySG_TG_all_tag
}
# * Target Group
resource "aws_lb_target_group" "myALB-TG" {
  name     = "myALB-TG"
  port     = var.http_port
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default.id
}
################################
# 1-[2] ALB
resource "aws_lb" "myALB" {
  name               = "myALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.mySG_TG.id]
  subnets            = data.aws_subnets.default.ids
}

# 1-[3] ALB Listener
resource "aws_lb_listener" "myALB_listener" {
  load_balancer_arn = aws_lb.myALB.arn
  port              = "${var.http_port}"
  protocol          = "HTTP"
  
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myALB-TG.arn
  }
}

################################
#2. LT + ASG
# 2-[1] ASG Security Group

# AMI: Amazon 2023 AMI
data "aws_ami" "Linux" {
  owners = ["137112412989"]
  most_recent = true
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.*-x86_64"]
  }
}

# 2-[2] Launch Template 
resource "aws_launch_template" "myLT" {
  name = "myLT"
  image_id = data.aws_ami.Linux.id
  instance_type = var.myLT_instance_type
  key_name = "mykeypair"
  vpc_security_group_ids = [aws_security_group.mySG_TG.id]
  user_data = filebase64("user_data.sh")
}

# 3.Auto Scaling Group(target_group_arns)
resource "aws_autoscaling_group" "myASG" {
  name                      = "myASG"
  max_size                  = var.myASG_max_size
  min_size                  = var.myASG_min_size
  health_check_type         = "ELB"
  vpc_zone_identifier       = data.aws_subnets.default.ids

  target_group_arns = [aws_lb_target_group.myALB-TG.arn]
  depends_on = [ aws_lb_target_group.myALB-TG ]

  launch_template {
    id = aws_launch_template.myLT.id
    version = "$Latest"
  }
  tag {
    key                 = "Name"
    value               = "myASG"
    propagate_at_launch = true
  }
}


################################

