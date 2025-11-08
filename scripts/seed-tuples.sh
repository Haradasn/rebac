#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/util.sh"

store_id="$(require_store_id)"
model_id="$(require_model_id)"
payload="$(cat "$ROOT_DIR/data/tuples.json")"

response="$(curl_json POST "/stores/$store_id/write?authorization_model_id=$model_id" "$payload")"
echo "seeded tuples: $response"
