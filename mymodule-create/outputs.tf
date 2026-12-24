output "vpc_id" {
  value = module.rianVPC.vpc_id
}

output "subnet_id" {
  value = module.rianVPC.subnet_id
}

output "public_ip" {
  value = module.rianEC2.public_ip
}