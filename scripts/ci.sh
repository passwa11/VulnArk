#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

(
  cd backend
  test -z "$(gofmt -l .)"
  go vet ./...
  go test ./...
)

if ! command -v npm >/dev/null 2>&1; then
  echo "npm not found, skip frontend checks"
  exit 0
fi

(
  cd frontend
  npm ci
  npm run lint
  npm run build
)
