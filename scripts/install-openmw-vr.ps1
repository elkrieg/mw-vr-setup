#Requires -Version 5.1
<#
.SYNOPSIS
  Extract OpenMW-VR archive/installer into local/OpenMW-VR/ and apply launch bats.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = ""
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.OpenMWVR

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match '^OpenMW-VR-.*\.(exe|7z|zip)$' } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "No OpenMW-VR archive in $($p.Downloads). Put OpenMW-VR-*.exe in Downloads (stage) or let download-public-engines.ps1 fallback."
  }
  $Archive = $hit.FullName
}

Write-Host "Extracting: $Archive"
Write-Host "Target:     $($p.OpenMWVR)"
Invoke-7zExtract -Archive $Archive -Destination $p.OpenMWVR -SevenZip $p.SevenZip

$exe = Join-Path $p.OpenMWVR "openmw_vr.exe"
if (-not (Test-Path $exe)) {
  throw "openmw_vr.exe missing after extract - wrong archive?"
}

$batSrc = Join-Path $p.ConfigRef "openmw-vr"
if (Test-Path $batSrc) {
  Copy-Item (Join-Path $batSrc "*.bat") $p.OpenMWVR -Force
}

Write-Host "OpenMW-VR ready: $exe"
