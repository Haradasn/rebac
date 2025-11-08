#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/util.sh"

if [[ -z "${USER:?set USER=user:alice}" ]]; then
  exit 1
fi
if [[ -z "${DOCUMENT:?set DOCUMENT=document:roadmap}" ]]; then
  exit 1
fi

relation="${RELATION:-viewer}"
store_id="$(require_store_id)"
model_id="$(require_model_id)"

read -r -d '' payload <<JSON || true
{
  "tuple_key": {
    "object": "$DOCUMENT",
    "relation": "$relation",
    "user": "$USER"
  },
  "authorization_model_id": "$model_id"
}
JSON

response="$(curl_json POST "/stores/$store_id/check" "$payload")"
echo "$response" | python3 -m json.tool
