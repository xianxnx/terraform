output "vpc_id" {
  value = aws_vpc.rianVPC.id
}

output "public_subnet_ids" {
  value      = aws_subnet.public[*].id
  depends_on = [aws_route_table_association.publicRTAsso]
}

# NAT 경로가 준비된 뒤에 EC2가 만들어지도록 depends_on 지정
output "private_subnet_ids" {
  value      = aws_subnet.private[*].id
  depends_on = [aws_route_table_association.privateRTAsso]
}