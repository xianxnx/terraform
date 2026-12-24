##/ec2/outputs.tf
output "public_ip" {
  value = aws_instance.myEC2.public_ip
}