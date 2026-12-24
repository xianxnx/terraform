output "vpc_id" {
  value = aws_vpc.rianVPC.id
}

output "subnet_id" {
  value = aws_subnet.rianPubSN.id
}
