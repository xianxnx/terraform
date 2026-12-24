provider "aws" {
  region = "us-east-2"
}

module "rianVPC" {
    source = "./modules/net"
    vpc_cidr = "172.16.0.0/16"
    PubSN_cidr= "172.16.1.0/24"

}
module "rianEC2" {
  source = "./modules/ec2"

  vpc_id    = module.rianVPC.vpc_id
  subnet_id = module.rianVPC.subnet_id
}
