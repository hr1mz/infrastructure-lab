set -eu
docker compose exec -T api python -c 'from app import status; assert status((1,))["database"]=="ready"'
docker compose exec -T edge nginx -t
curl --retry 8 --retry-connrefused -fsS "http://localhost:${PORT:-18080}/ready" | grep ready
