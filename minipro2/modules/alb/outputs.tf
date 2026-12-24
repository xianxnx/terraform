output "dns_name" {
  value = aws_lb.rianALB.dns_name
}

# Listener가 TG를 ALB에 연결한 뒤에 ASG가 만들어지도록 depends_on 지정
output "target_group_arn" {
  value      = aws_lb_target_group.rianALB-TG.arn
  depends_on = [aws_lb_listener.http]
}
