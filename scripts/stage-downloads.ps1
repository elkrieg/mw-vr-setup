#Requires -Version 5.1
<#
.SYNOPSIS
  Copy known mod/tool archives from a source folder into local/downloads/.

.DESCRIPTION
  Default source is the user Downloads folder. Skips files that already exist
  with the same name unless -Force.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$SourceDir = (Join-Path $env:USERPROFILE "Downloads"),
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.Downloads

if (-not (Test-Path $SourceDir)) {
  throw "Source not found: $SourceDir"
}

$patterns = @(
  "Patch for Purists*",
  "Morrowind Optimization Patch*",
  "Project Atlas*",
  "Better Balanced Combat*",
  "OpenMW Containers Animated*",
  "Expansion Delay*",
  "NighttimeDoorLocks*",
  "Height Maps*",
  "Normal Maps*",
  "Smart Ammo*",
  "smart-ammo*",
  "SmartAmmo*",
  "ModOrganizer-to-OpenMW*",
  "Near Vanilla*",
  "Road Sign*",
  "TES3Morrowind_s.zip",
  "Graphic Herbalism*",
  "NPC Schedule*",
  "OpenMW Impact Effects*",
  "Lua Physics*",
  "Better VR Grabbing*",
  "Unofficial Morrowind Official Plugins*",
  "Dynamic Timescale*",
  "OpenMW-VR-*",
  "Mod.Organizer-*"
)

$copied = 0
$skipped = 0
foreach ($pat in $patterns) {
  Get-ChildItem -Path $SourceDir -File -Filter $pat -ErrorAction SilentlyContinue | ForEach-Object {
    $dest = Join-Path $p.Downloads $_.Name
    if ((Test-Path $dest) -and -not $Force) {
      Write-Host "SKIP $($_.Name)"
      $skipped++
      return
    }
    Copy-Item $_.FullName $dest -Force
    Write-Host "COPY $($_.Name)"
    $copied++
  }
}

Write-Host "Staged: $copied  skipped: $skipped  -> $($p.Downloads)"
