#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REMOTE_DIR="${1:-/opt/p2pool-node}"

"${SCRIPT_DIR}/deploy_remote.sh" "localroot" "${REMOTE_DIR}"
