#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

(
  cd backend
  test -z "$(gofmt -l .)"
  go vet ./...
  go test ./...
)

(
  cd frontend
  npm ci
  npm run lint
  npm run build
)
