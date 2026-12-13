#!/usr/bin/env bash
# Выкладка сайта djina.ai на сервер.
# Заливает главную страницу в папку, которую отдаёт веб-сервер.
# Запускать из корня репозитория: ./deploy.sh
set -euo pipefail

HOST="${DJINA_HOST:-109.248.20.149}"
USER="${DJINA_USER:-djina-deploy}"
KEY="${DJINA_KEY:-$HOME/.ssh/djina_deploy}"
SRC="$(cd "$(dirname "$0")" && pwd)"

[ -f "$SRC/index.html" ] || { echo "нет файла index.html"; exit 1; }

echo "Проверяю вход на сервер..."
sftp -i "$KEY" -o BatchMode=yes -o StrictHostKeyChecking=yes "$USER@$HOST" <<'EOF' >/dev/null
pwd
EOF

echo "Заливаю страницу..."
sftp -i "$KEY" -o BatchMode=yes -o StrictHostKeyChecking=yes "$USER@$HOST" <<EOF
cd /public
put $SRC/index.html index.html
ls -l
EOF

echo "Проверяю ответ домена..."
code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 https://djina.ai/)
echo "djina.ai отдаёт код $code"
[ "$code" = "200" ] || { echo "Сайт не отвечает кодом 200 — смотри выше"; exit 1; }

echo "Проверяю, что страница открывается и по полному имени файла..."
code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 https://djina.ai/index.html)
echo "djina.ai/index.html отдаёт код $code"

echo "Готово."
