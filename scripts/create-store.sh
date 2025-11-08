#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/util.sh"

payload='{"name":"ReBAC Sample Store"}'
response="$(curl_json POST "/stores" "$payload")"
store_id="$(python3 -c "import json,sys; print(json.loads(sys.stdin.read())['id'])" <<<"$response")"

echo "$store_id" > "$STORE_ID_FILE"
echo "created store $store_id"
