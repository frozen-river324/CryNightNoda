#!/usr/bin/env bash
set -Eeuo pipefail

REMOTE_HOST="${1:-localroot}"
REMOTE_DIR="${2:-/opt/p2pool-node}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[1/5] Create remote directories"
ssh "${REMOTE_HOST}" "mkdir -p '${REMOTE_DIR}/web' '${REMOTE_DIR}/data/monero' '${REMOTE_DIR}/data/p2pool'"

echo "[2/5] Upload stack files"
scp "${SCRIPT_DIR}/docker-compose.yml" "${SCRIPT_DIR}/.env.example" "${SCRIPT_DIR}/README.md" "${REMOTE_HOST}:${REMOTE_DIR}/"
scp "${SCRIPT_DIR}/web/index.html" "${REMOTE_HOST}:${REMOTE_DIR}/web/index.html"

if [[ -f "${SCRIPT_DIR}/.env" ]]; then
  echo "[3/5] Upload local .env"
  scp "${SCRIPT_DIR}/.env" "${REMOTE_HOST}:${REMOTE_DIR}/.env"
else
  echo "[3/5] Prepare remote .env from .env.example"
  ssh "${REMOTE_HOST}" "cd '${REMOTE_DIR}' && [[ -f .env ]] || cp .env.example .env"
fi

echo "[4/5] Pull images"
ssh "${REMOTE_HOST}" "cd '${REMOTE_DIR}' && docker compose --env-file .env pull"

echo "[5/5] Start services"
ssh "${REMOTE_HOST}" "cd '${REMOTE_DIR}' && docker compose --env-file .env up -d"

echo
echo "Done."
echo "Remote path: ${REMOTE_DIR}"
echo "Tip: run 'ssh ${REMOTE_HOST} \"cd ${REMOTE_DIR}; docker compose ps\"'"
