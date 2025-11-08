#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT_DIR/.env"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_FILE"
fi

OPENFGA_API_URL="${OPENFGA_API_URL:-http://localhost:8080}"
STORE_ID_FILE="${STORE_ID_FILE:-$ROOT_DIR/store.id}"
MODEL_ID_FILE="${MODEL_ID_FILE:-$ROOT_DIR/.openfga-model}"

function auth_header() {
  if [[ -n "${OPENFGA_API_TOKEN:-}" ]]; then
    printf 'Authorization: Bearer %s' "$OPENFGA_API_TOKEN"
  fi
}

function curl_json() {
  local method="$1"
  local path="$2"
  local body="$3"

  local args=("-sS" "-X" "$method" "$OPENFGA_API_URL$path" "-H" "Content-Type: application/json")
  local header
  header="$(auth_header || true)"
  if [[ -n "$header" ]]; then
    args+=("-H" "$header")
  fi

  if [[ -n "$body" ]]; then
    args+=("-d" "$body")
  fi

  curl "${args[@]}"
}

function require_store_id() {
  if [[ ! -s "$STORE_ID_FILE" ]]; then
    echo "store id not found. run 'make create-store' first." >&2
    exit 1
  fi
  cat "$STORE_ID_FILE"
}

function require_model_id() {
  if [[ ! -s "$MODEL_ID_FILE" ]]; then
    echo "model id not found. run 'make apply-model' first." >&2
    exit 1
  fi
  cat "$MODEL_ID_FILE"
}
