#Requires -Version 5.1
<#
.SYNOPSIS
  Install Smart Ammo into local/MO2/mods/Smart Ammo for OpenMW-Lua from a Nexus archive in local/downloads/.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = ""
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match 'smart-ammo|Smart Ammo' } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) { throw "No Smart Ammo archive in $($p.Downloads)" }
  $Archive = $hit.FullName
}

$stage = Join-Path $p.Staging "smart-ammo"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Ensure-Directory $stage
Invoke-7zExtract -Archive $Archive -Destination $stage -SevenZip $p.SevenZip

$omw = Get-ChildItem $stage -Recurse -Filter "smart-ammo.omwscripts" | Select-Object -First 1
if (-not $omw) { throw "smart-ammo.omwscripts not found in $Archive" }

$dest = Join-Path $p.MO2Mods "Smart Ammo for OpenMW-Lua"
Ensure-Directory $dest
Copy-Item $omw.FullName (Join-Path $dest "smart-ammo.omwscripts") -Force

# copy sibling files from same folder (meta.ini etc. optional)
$srcDir = Split-Path $omw.FullName -Parent
Get-ChildItem $srcDir -File | ForEach-Object {
  Copy-Item $_.FullName (Join-Path $dest $_.Name) -Force
}

Write-Host "Installed Smart Ammo -> $dest"
