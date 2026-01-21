$ErrorActionPreference = "Stop"

param(
  [string]$BaseUrl = "http://localhost:8080/api/v1",
  [string]$Username = "admin",
  [string]$Password = "admin123"
)

function Invoke-JsonPost([string]$Url, [string]$BodyJson) {
  $out = & curl.exe -sS -X POST $Url -H "Content-Type: application/json" -d $BodyJson
  return $out | ConvertFrom-Json
}

function Invoke-Import([string]$Url, [string]$Token, [string]$FilePath) {
  $out = & curl.exe -sS -X POST $Url -H "Authorization: Bearer $Token" -F ("file=@{0}" -f $FilePath)
  return $out | ConvertFrom-Json
}

$login = Invoke-JsonPost "$BaseUrl/auth/login" ("{""username"":""{0}"",""password"":""{1}""}" -f $Username, $Password)
if ($login.code -ne 200 -or -not $login.data.token) {
  throw ("登录失败: " + ($login | ConvertTo-Json -Depth 5))
}

$token = $login.data.token

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$templatesDir = Join-Path $repoRoot "frontend\\public\\templates"

$cases = @(
  @{ name = "资产导入"; endpoint = "assets/import"; file = (Join-Path $templatesDir "asset_import_template.csv") },
  @{ name = "漏洞导入"; endpoint = "vulnerabilities/import"; file = (Join-Path $templatesDir "vulnerabilities_template.json") },
  @{ name = "漏洞库导入"; endpoint = "vulndb/import"; file = (Join-Path $templatesDir "vulndb_template.json") }
)

foreach ($c in $cases) {
  if (-not (Test-Path $c.file)) {
    throw ("找不到模板文件: " + $c.file)
  }

  $resp = Invoke-Import ("$BaseUrl/" + $c.endpoint) $token $c.file

  $data = $resp.data
  $success = 0
  $failed = 0
  if ($data) {
    if ($data.successCount -ne $null) { $success = [int]$data.successCount }
    elseif ($data.success -ne $null) { $success = [int]$data.success }
    elseif ($data.imported -ne $null) { $success = [int]$data.imported }

    if ($data.failCount -ne $null) { $failed = [int]$data.failCount }
    elseif ($data.failed -ne $null) { $failed = [int]$data.failed }
  }

  Write-Host ("[{0}] code={1} success={2} failed={3} message={4}" -f $c.name, $resp.code, $success, $failed, $resp.message)

  if ($failed -gt 0) {
    $details = $data.errors
    if (-not $details) { $details = $data.failed_details }
    if ($details) {
      Write-Host "失败详情（最多10条）："
      $details | Select-Object -First 10 | ForEach-Object { Write-Host ("- " + $_) }
    }
  }
}
