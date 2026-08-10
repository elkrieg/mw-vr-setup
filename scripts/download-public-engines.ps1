#Requires -Version 5.1
<#
.SYNOPSIS
  Backup: ensure OpenMW-VR / MO2 archives exist under local/downloads/.

.DESCRIPTION
  Primary path is the user downloading engines into Downloads, then stage-downloads.ps1.
  This script only downloads into local/downloads/ when a file is still missing
  (or -Force). Prefer running after stage-downloads.ps1.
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

$fetched = 0
foreach ($item in $items) {
  $out = Join-Path $p.Downloads $item.Name
  if ((Test-Path $out) -and -not $Force) {
    Write-Host "SKIP exists (user/staged): $($item.Name)"
    continue
  }
  Write-Host "FALLBACK download $($item.Name) ..."
  Invoke-WebRequest -Uri $item.Url -OutFile $out -UserAgent "mw-vr-setup"
  Write-Host ("OK {0:N1} MB" -f ((Get-Item $out).Length / 1MB))
  $fetched++
}

if ($fetched -eq 0) {
  Write-Host "No engine downloads needed. Files in $($p.Downloads)"
} else {
  Write-Host "Fetched $fetched engine archive(s) into $($p.Downloads)"
}
