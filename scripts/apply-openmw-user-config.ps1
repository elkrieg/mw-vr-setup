#Requires -Version 5.1
<#
.SYNOPSIS
  Apply config-reference user openmw.cfg + settings.cfg into Documents\My Games\OpenMW.

.DESCRIPTION
  Rewrites __OPENMW_VR__ placeholders to local/OpenMW-VR. Backs up existing files first.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$MorrowindPath,
  [string]$OpenMWUserDir = (Join-Path $env:USERPROFILE "Documents\My Games\OpenMW"),
  [switch]$SkipSettings
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot -MorrowindPath $MorrowindPath
Ensure-Directory $OpenMWUserDir

if (-not (Test-Path $p.OpenMWVR)) {
  throw "OpenMW-VR folder missing: $($p.OpenMWVR)"
}

$refUser = Join-Path $p.ConfigRef "openmw.cfg.user-documents"
$refSettings = Join-Path $p.ConfigRef "settings.cfg"
if (-not (Test-Path $refUser)) { throw "Missing $refUser" }

$userCfg = Join-Path $OpenMWUserDir "openmw.cfg"
$bak = Write-BackupIfExists -Path $userCfg -Tag "before-local"
if ($bak) { Write-Host "Backup: $bak" }

$text = Get-Content $refUser -Raw
$text = $text.Replace('__OPENMW_VR__', $p.OpenMWVR)
$text = $text.Replace('__OPENMW_VR_FWD__', (ConvertTo-FwdSlash $p.OpenMWVR))
$text = $text.Replace('__MORROWIND_DATA__', $p.MorrowindData)
$text = $text.Replace('__MORROWIND_DATA_FWD__', (ConvertTo-FwdSlash $p.MorrowindData))
[System.IO.File]::WriteAllText($userCfg, $text)
Write-Host "Wrote $userCfg"
Select-String -Path $userCfg -Pattern '^(resources=|data=|content=)' | ForEach-Object { $_.Line }

if (-not $SkipSettings) {
  if (-not (Test-Path $refSettings)) { throw "Missing $refSettings" }
  $settings = Join-Path $OpenMWUserDir "settings.cfg"
  $bakS = Write-BackupIfExists -Path $settings -Tag "before-local"
  if ($bakS) { Write-Host "Backup: $bakS" }
  Copy-Item $refSettings $settings -Force
  Write-Host "Wrote $settings"
}
