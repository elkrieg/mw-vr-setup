#Requires -Version 5.1
<#
.SYNOPSIS
  Extract Mod Organizer 2 archive into local/MO2/.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = ""
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match '^Mod\.Organizer-.*\.(7z|zip)$' } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "No MO2 archive in $($p.Downloads). Put Mod.Organizer-*.7z in Downloads (stage) or let download-public-engines.ps1 fallback."
  }
  $Archive = $hit.FullName
}

Write-Host "Extracting: $Archive"
Write-Host "Target:     $($p.MO2)"
Invoke-7zExtract -Archive $Archive -Destination $p.MO2 -SevenZip $p.SevenZip

$exe = Join-Path $p.MO2 "ModOrganizer.exe"
if (-not (Test-Path $exe)) {
  throw "ModOrganizer.exe missing after extract - wrong archive?"
}

Write-Host "MO2 ready: $exe"
Write-Host "Next: scripts/bootstrap-mo2-portable.ps1"
