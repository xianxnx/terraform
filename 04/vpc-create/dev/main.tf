# vpc-create/
# ├── dev/                  ← terraform 명령을 실행하는 곳 (루트 모듈)
# │   ├── main.tf           ← provider + vpc, ec2 모듈 호출 (지휘자)
# │   ├── variables.tf      ← dev 자체의 변수 (필요할 때)
# │   └── outputs.tf        ← dev의 최종 출력 (apply 후 터미널에 표시)
# └── modules/
#     ├── vpc/
#     │   ├── main.tf       ← VPC, Subnet 리소스 생성
#     │   ├── variables.tf  ← 입력 받는 곳: vpc_cidr, pubsn_cidr
#     │   └── outputs.tf    ← 내보내는 곳: vpc_id, subnet_id
#     └── ec2/
#         ├── main.tf       ← SG, EC2 리소스 생성
#         ├── variables.tf  ← 입력 받는 곳: vpc_id, subnet_id, mySG_tag
#         └── outputs.tf    ← 내보내는 곳 (필요한 값)


provider "aws" {
  region = "us-east-2"
}

module "myvpc" {
    source ="../modules/vpc" 

    vpc_cidr = "172.16.0.0/16"
    pubsn_cidr = "172.16.1.0/24"
}

module "ec2" {
  source = "../modules/ec2"
  vpc_id = module.myvpc.vpc_id
  subnet_id = module.myvpc.subnet_id
}

