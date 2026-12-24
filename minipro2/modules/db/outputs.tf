# DB 서버가 실제로 뜬 뒤에 EC2가 만들어지도록 depends_on 지정
output "endpoint" {
  value      = aws_rds_cluster.rianRDS.endpoint
  depends_on = [aws_rds_cluster_instance.rianRDS_instance]
}

output "secret_arn" {
  value = aws_rds_cluster.rianRDS.master_user_secret[0].secret_arn
}