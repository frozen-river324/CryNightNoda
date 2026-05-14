#!/usr/bin/env bash
set -Eeuo pipefail

REMOTE_HOST="${1:-localroot}"
REMOTE_DIR="${2:-/opt/p2pool-node}"

ssh "${REMOTE_HOST}" "cd '${REMOTE_DIR}' && docker compose --env-file .env logs -f --since=5m monerod p2pool | grep --line-buffered -E 'Synced|monerod is|not synchronized|busy syncing|Stratum|SideChain|WARNING|ERROR'"
