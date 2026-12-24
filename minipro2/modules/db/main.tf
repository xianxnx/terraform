resource "aws_db_subnet_group" "rianDBG" {
  name       = "${var.name}-db-subnet"
  subnet_ids = var.subnet_ids
}

resource "aws_rds_cluster" "rianRDS" {
  cluster_identifier     = "${var.name}-db"
  engine                 = "aurora-mysql"
  database_name          = "minipro"
  master_username        = "admin"
  db_subnet_group_name   = aws_db_subnet_group.rianDBG.name
  vpc_security_group_ids = [var.sg_id]
  storage_encrypted      = true

  # 비밀번호를 코드에 쓰지 않고 Secrets Manager가 생성, 보관
  manage_master_user_password = true

  # 실습용: destroy할 때 최종 스냅샷을 만들지 않음
  skip_final_snapshot = true
}

# 클러스터 안의 실제 DB 서버 2대 (writer 1, reader 1)
resource "aws_rds_cluster_instance" "rianRDS_instance" {
  count = 2

  identifier         = "${var.name}-db-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.rianRDS.id
  engine             = aws_rds_cluster.rianRDS.engine
  instance_class     = "db.t3.medium"
}
