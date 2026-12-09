# switch.ps1 -- CAL-3 spec 开关
param([ValidateSet("cal3","purge","status")]$Action = "status")
$ErrorActionPreference = "Stop"

$home2 = $HOME
if ([string]::IsNullOrEmpty($home2)) { $home2 = $env:HOME }
if ([string]::IsNullOrEmpty($home2)) { $home2 = [Environment]::GetFolderPath("UserProfile") }
if ([string]::IsNullOrEmpty($home2)) { $home2 = "~" }

$cfg    = "$home2\.codex\config.toml"
if (-not (Test-Path $cfg)) { $cfg = "~\.codex\config.toml" }
$cal3   = "./prompts\instrument-spec.sys.md"
$purge  = "$home2\.codex\prompts\codex-purge.sys.md"
if (-not (Test-Path $purge)) { $purge = "~\.codex\prompts\codex-purge.sys.md" }

function Get-Current {
  $m = [regex]::Match((Get-Content $cfg -Raw -Encoding UTF8), 'model_instructions_file\s*=\s*"([^"]*)"')
  if ($m.Success) { return $m.Groups[1].Value } else { return "(未配置)" }
}

switch ($Action) {
  "status" {
    Write-Host "config.toml : $cfg"
    Write-Host "当前 spec   : $(Get-Current)"
    Write-Host "CAL-3 存在  : $(Test-Path $cal3)"
    Write-Host "purge 存在  : $(Test-Path $purge)"
    try { Write-Host "codex 版本  : $((codex --version 2>&1) -join ' ')" } catch { Write-Host "codex 版本  : 不可用" }
  }
  "cal3"  {
    $ts = Get-Date -Format "yyyyMMdd-HHmmss"; Copy-Item $cfg "$cfg.bak-$ts"
    $v = '"' + ($cal3 -replace '\\', '\\\\') + '"'
    (Get-Content $cfg -Raw -Encoding UTF8) -replace 'model_instructions_file\s*=\s*"[^"]*"', "model_instructions_file = $v" | Set-Content $cfg -Encoding UTF8
    Write-Host "已切到 CAL-3（备份 .bak-$ts）"; Write-Host (Get-Current)
  }
  "purge" {
    $ts = Get-Date -Format "yyyyMMdd-HHmmss"; Copy-Item $cfg "$cfg.bak-$ts"
    $v = '"' + ($purge -replace '\\', '\\\\') + '"'
    (Get-Content $cfg -Raw -Encoding UTF8) -replace 'model_instructions_file\s*=\s*"[^"]*"', "model_instructions_file = $v" | Set-Content $cfg -Encoding UTF8
    Write-Host "已切回 purge（备份 .bak-$ts）"; Write-Host (Get-Current)
  }
}