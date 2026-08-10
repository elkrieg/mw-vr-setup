#Requires -Version 5.1
<#
.SYNOPSIS
  Install ModOrganizer-to-OpenMW plugin files into local/MO2/plugins/.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = ""
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot

if (-not (Test-Path (Join-Path $p.MO2 "ModOrganizer.exe"))) {
  throw "MO2 not installed at $($p.MO2)"
}
Ensure-Directory $p.MO2Plugins

if (-not $Archive) {
  $hit = Find-Download -Paths $p -Filter "ModOrganizer-to-OpenMW*.7z"
  $Archive = $hit.FullName
}

$stage = Join-Path $p.Staging "OpenMWExport"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Ensure-Directory $stage
Invoke-7zExtract -Archive $Archive -Destination $stage -SevenZip $p.SevenZip

$py = Get-ChildItem $stage -Recurse -Filter "OpenMWExport.py" | Select-Object -First 1
$ico = Get-ChildItem $stage -Recurse -Filter "openmw.ico" | Select-Object -First 1
if (-not $py) { throw "OpenMWExport.py not found in $Archive" }

Copy-Item $py.FullName (Join-Path $p.MO2Plugins "OpenMWExport.py") -Force
if ($ico) {
  Copy-Item $ico.FullName (Join-Path $p.MO2Plugins "openmw.ico") -Force
}

& (Join-Path $PSScriptRoot "patch-openmw-export-local.ps1") -RepoRoot $RepoRoot

Write-Host "Installed + patched OpenMWExport.py into $($p.MO2Plugins)"
Write-Host "Export is forced to local\OpenMW-VR\openmw.cfg"
Write-Host "Export plugin installed (ModOrganizer-to-OpenMW)."
Write-Host "Initial local cfg also comes from write-openmw-local-cfg.ps1."
Write-Host "Later: Tools -> Export to OpenMW if you change mods in MO2."
