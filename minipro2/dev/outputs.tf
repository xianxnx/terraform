# apply 마지막에 웹 페이지를 직접 요청해서 결과 확인
data "http" "web" {
  url = "http://${module.alb.dns_name}/index.php"

  # ALB와 EC2가 준비될 때까지 10초 간격으로 재시도
  retry {
    attempts     = 30
    min_delay_ms = 10000
    max_delay_ms = 10000
  }

  depends_on = [module.asg]
}

output "web_url" {
  value = "http://${module.alb.dns_name}/index.php"
}

output "db_endpoint" {
  value = module.db.endpoint
}

output "db_status" {
  value = strcontains(data.http.web.response_body, "DB login: OK") ? "DB 연결 성공" : "DB 연결 실패 또는 EC2 준비 중"
}