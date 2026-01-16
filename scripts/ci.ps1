$ErrorActionPreference = "Stop"

Push-Location (Join-Path $PSScriptRoot "..\\backend")
$gofmtOutput = gofmt -l .
if ($gofmtOutput) {
  throw ("gofmt issues:`n" + ($gofmtOutput -join "`n"))
}
go vet ./...
go test ./...
Pop-Location

Push-Location (Join-Path $PSScriptRoot "..\\frontend")
npm ci
npm run lint
npm run build
Pop-Location
