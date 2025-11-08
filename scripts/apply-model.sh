#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/util.sh"

store_id="$(require_store_id)"
model_path="$ROOT_DIR/model.json"
if [[ ! -f "$model_path" ]]; then
  echo "model.json not found" >&2
  exit 1
fi

auth_header_value="$(auth_header || true)"
args=("-sS" "-X" "POST" "$OPENFGA_API_URL/stores/$store_id/authorization-models" "-H" "Content-Type: application/json")
if [[ -n "$auth_header_value" ]]; then
  args+=("-H" "$auth_header_value")
fi

response="$(curl "${args[@]}" --data-binary @"$model_path")"
model_id="$(python3 -c "import json,sys; print(json.loads(sys.stdin.read())['authorization_model_id'])" <<<"$response")"

echo "$model_id" > "$MODEL_ID_FILE"
echo "applied model $model_id"
