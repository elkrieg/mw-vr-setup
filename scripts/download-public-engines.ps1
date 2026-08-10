#Requires -Version 5.1
<#
.SYNOPSIS
  Download public (non-Nexus) engine/tool archives into local/downloads/.

.DESCRIPTION
  Fetches OpenMW-VR and Mod Organizer 2 when missing.
  All mods (including Smart Ammo) come from Nexus via the user.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.Downloads

$items = @(
  @{
    Name = "OpenMW-VR-0.50.1-win64.exe"
    Url  = "https://github.com/madsbuvi/openmw/releases/download/openmw-vr-0.50.1-rc2/OpenMW-VR-0.50.1-win64.exe"
  },
  @{
    Name = "Mod.Organizer-2.5.2.7z"
    Url  = "https://github.com/ModOrganizer2/modorganizer/releases/download/v2.5.2/Mod.Organizer-2.5.2.7z"
  }
)

foreach ($item in $items) {
  $out = Join-Path $p.Downloads $item.Name
  if ((Test-Path $out) -and -not $Force) {
    Write-Host "SKIP exists: $($item.Name)"
    continue
  }
  Write-Host "Downloading $($item.Name) ..."
  Invoke-WebRequest -Uri $item.Url -OutFile $out -UserAgent "mw-vr-setup"
  Write-Host ("OK {0:N1} MB" -f ((Get-Item $out).Length / 1MB))
}

Write-Host "Done. Files in $($p.Downloads)"
