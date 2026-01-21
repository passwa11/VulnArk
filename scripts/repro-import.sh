#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-http://localhost:8080/api/v1}"
USERNAME="${USERNAME:-admin}"
PASSWORD="${PASSWORD:-admin123}"

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATES_DIR="$ROOT_DIR/frontend/public/templates"

login_resp="$(curl -sS -X POST "$BASE_URL/auth/login" -H 'Content-Type: application/json' -d "{\"username\":\"$USERNAME\",\"password\":\"$PASSWORD\"}")"
token=""
if command -v python3 >/dev/null 2>&1; then
  token="$(printf '%s' "$login_resp" | python3 -c 'import json,sys; print(json.load(sys.stdin)["data"]["token"])')"
elif command -v python >/dev/null 2>&1; then
  token="$(printf '%s' "$login_resp" | python -c 'import json,sys; print(json.load(sys.stdin)["data"]["token"])')"
else
  token="$(printf '%s' "$login_resp" | sed -n 's/.*"token"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
fi

if [[ -z "$token" ]]; then
  echo "failed to parse token from login response" >&2
  echo "$login_resp" >&2
  exit 1
fi

import_one() {
  local name="$1"
  local endpoint="$2"
  local file="$3"

  if [[ ! -f "$file" ]]; then
    echo "missing template: $file" >&2
    exit 1
  fi

  local resp
  resp="$(curl -sS -X POST "$BASE_URL/$endpoint" -H "Authorization: Bearer $token" -F "file=@$file")"
  echo "[$name] $resp"
}

import_one "资产导入" "assets/import" "$TEMPLATES_DIR/asset_import_template.csv"
import_one "漏洞导入" "vulnerabilities/import" "$TEMPLATES_DIR/vulnerabilities_template.json"
import_one "漏洞库导入" "vulndb/import" "$TEMPLATES_DIR/vulndb_template.json"
