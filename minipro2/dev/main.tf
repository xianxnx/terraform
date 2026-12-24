terraform {
  required_version = ">= 1.11.1"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"
}

# 1. VPC, public subnet x 2, private subnet x 2
module "net" {
  source = "../modules/net"

  name          = var.name
  vpc_cidr      = "10.0.0.0/16"
  azs           = ["ap-northeast-2a", "ap-northeast-2c"]
  public_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
}

# 2. 보안 그룹 3개 (ALB, WEB, DB)
module "sg" {
  source = "../modules/sg"

  name   = var.name
  vpc_id = module.net.vpc_id
}

# 3. DB 클러스터
module "db" {
  source = "../modules/db"

  name       = var.name
  subnet_ids = module.net.private_subnet_ids
  sg_id      = module.sg.db_sg_id
}

# 4. ALB, Target Group, Listener
module "alb" {
  source = "../modules/alb"

  name       = var.name
  vpc_id     = module.net.vpc_id
  subnet_ids = module.net.public_subnet_ids
  sg_id      = module.sg.alb_sg_id
}

# 5. ASG (EC2 x 2)
module "asg" {
  source = "../modules/asg"

  name             = var.name
  subnet_ids       = module.net.private_subnet_ids
  sg_id            = module.sg.web_sg_id
  target_group_arn = module.alb.target_group_arn
  db_endpoint      = module.db.endpoint
  db_secret_arn = module.db.secret_arn
}