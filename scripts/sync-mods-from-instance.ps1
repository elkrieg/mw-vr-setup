#Requires -Version 5.1
<#
.SYNOPSIS
  Copy enabled mod folders from another MO2 mods directory into local/MO2/mods/.

.DESCRIPTION
  Reads enabled (+Name) entries from config-reference/MO2-modlist.txt (or -Modlist).
  Default source is the global AppData Morrowind instance mods folder.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$SourceMods = (Join-Path $env:LOCALAPPDATA "ModOrganizer\Morrowind\mods"),
  [string]$Modlist = "",
  [string[]]$ExcludeMods = @(
    "Akella",
    "Graphic Herbalism",
    "Smart Ammo for OpenMW-Lua",
    "NPC Schedule",
    "Project Atlas",
    "Morrowind Optimization Patch",
    "OpenMW Impact Effects",
    "Lua Physics",
    "Better VR Grabbing Update"
  ),
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

if (-not $Modlist) {
  $Modlist = Join-Path $p.ConfigRef "MO2-modlist.txt"
}
if (-not (Test-Path $Modlist)) { throw "Modlist not found: $Modlist" }
if (-not (Test-Path $SourceMods)) { throw "Source mods not found: $SourceMods" }

$names = @(Get-EnabledModNamesFromModlist -ModlistPath $Modlist)
if ($names.Count -eq 0) { throw "No enabled (+) mods in $Modlist" }

foreach ($name in $names) {
  if ($ExcludeMods -contains $name) {
    Write-Host "SKIP (dedicated installer): $name"
    continue
  }
  $src = Join-Path $SourceMods $name
  $dst = Join-Path $p.MO2Mods $name
  if (-not (Test-Path $src)) {
    Write-Host "MISSING source: $name"
    continue
  }
  if ((Test-Path $dst) -and -not $Force) {
    Write-Host "SKIP exists: $name"
    continue
  }
  if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
  Write-Host "COPY $name"
  robocopy $src $dst /E /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
  if ($LASTEXITCODE -ge 8) {
    throw "robocopy failed for $name (code $LASTEXITCODE)"
  }
}

Write-Host "Mods in $($p.MO2Mods):"
Get-ChildItem $p.MO2Mods -Directory | ForEach-Object { "  $($_.Name)" }
# robocopy success codes are 0-7; clear so callers don't treat 1 as failure
$global:LASTEXITCODE = 0
exit 0
