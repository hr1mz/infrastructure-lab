# Infrastructure lab

Terraform отслеживает порт и хеши файлов. При изменениях terraform_data вызывает Ansible на localhost. Playbook создаёт пароль один раз, применяет Docker Compose и проверяет готовность.

    127.0.0.1:18080 → Nginx → FastAPI /ready → PostgreSQL 16

## Полный запуск

На Linux нужны Terraform ≥1.5, ansible-core и Docker Compose v2. Проверьте deploy.yml перед запуском local-exec.

    terraform init
    terraform validate
    terraform apply -var port=18080
    curl -fsS http://127.0.0.1:18080/ready

Ожидается database=ready. Для ручных команд экспортируйте такой же PORT. При остановке без изменения файлов используйте ansible-playbook deploy.yml. Terraform не отслеживает состояние контейнеров, terraform destroy удаляет запись в state, сервисы останавливаются через docker compose down.

## Диагностика

При 502 проверьте docker compose logs edge api и docker compose exec edge nginx -t. При 503 проверьте docker compose exec db pg_isready -U postgres. Остановите db, убедитесь в ошибке готовности, выполните docker compose start db и повторите запрос. После пересоздания api перезапустите edge для обновления DNS. Потеря secret требует восстановления файла либо смены пароля в БД. Генерация нового файла не меняет пароль в существующем томе. Учебный API использует владельца локальной БД, для рабочего окружения нужна роль минимальных прав.

## Быстрый запуск и проверка

Linux, Docker Compose v2, Bash, OpenSSL, curl и Python 3.

    umask 077
    test -s secret || openssl rand -hex 32 >secret
    docker compose config -q
    docker compose up -d --wait --build
    bash test.sh
    docker compose logs --tail 40
    docker compose down

Тесты запускайте в изолированном стенде. Не добавляйте secret в Git и не перезаписывайте его при обновлении. Для отката восстановите предыдущую версию из Git и повторите запуск с сохранёнными томами и секретом. GitHub Actions запускает тесты на push и pull request, для тега v* после проверки сохраняет архив образа приложения. Доставка ограничена артефактом без развёртывания на внешнем сервере.
