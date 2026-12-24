#!/bin/bash
dnf install -y httpd php php-fpm php-mysqli

# Secrets Manager에서 DB 계정 정보를 읽음 (IAM 권한 반영이 늦을 수 있어 재시도)
for i in $(seq 1 12); do
  SECRET=$(aws secretsmanager get-secret-value --region ap-northeast-2 \
    --secret-id "${db_secret_arn}" --query SecretString --output text) && break
  sleep 5
done

# 웹에서 접근할 수 없는 위치에 저장
echo "$SECRET" > /etc/minipro2-db.json
chown root:apache /etc/minipro2-db.json
chmod 640 /etc/minipro2-db.json

cat > /var/www/html/index.php <<'EOF'
<?php
$host = "${db_endpoint}";
$secret = json_decode(file_get_contents("/etc/minipro2-db.json"), true) ?? [];

echo "<h1>minipro2</h1>";
echo "<p>WEB/WAS: " . gethostname() . "</p>";
echo "<p>PHP: " . phpversion() . "</p>";

try {
    $db = mysqli_init();
    $db->options(MYSQLI_OPT_CONNECT_TIMEOUT, 3);
    $db->real_connect($host, $secret["username"] ?? "", $secret["password"] ?? "", "minipro");
    $row = $db->query("SELECT VERSION() AS v")->fetch_assoc();
    echo "<p>DB login: OK (MySQL " . $row["v"] . ")</p>";
} catch (Throwable $e) {
    error_log($e->getMessage());
    echo "<p>DB login: FAIL</p>";
}
EOF

systemctl enable --now php-fpm httpd
