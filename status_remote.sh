#!/usr/bin/env bash
set -Eeuo pipefail

REMOTE_HOST="${1:-localroot}"
REMOTE_DIR="${2:-/opt/p2pool-node}"

echo "== Compose status =="
ssh "${REMOTE_HOST}" "cd '${REMOTE_DIR}' && docker compose --env-file .env ps"

echo
echo "== Monerod sync (last line) =="
ssh "${REMOTE_HOST}" "cd '${REMOTE_DIR}' && docker compose --env-file .env logs --no-color monerod | grep 'Synced ' | tail -n 1 || true"

echo
echo "== P2Pool state (last lines) =="
ssh "${REMOTE_HOST}" "cd '${REMOTE_DIR}' && docker compose --env-file .env logs --no-color p2pool | grep -E 'monerod is|not synchronized|busy syncing|Stratum|SideChain|ERROR|WARNING' | tail -n 5 || true"
