#Requires -Version 5.1
<#
.SYNOPSIS
  Install Graphic Herbalism (OpenMW) as a portable MO2 mesh/texture mod.

.DESCRIPTION
  Expects a Graphic Herbalism*.7z in local/downloads/ (staged from Nexus).
  Installs only "00 Core + Vanilla Meshes" into local/MO2/mods/Graphic Herbalism/
  (meshes/textures; MWSE scripts in the archive are unused by OpenMW-VR).

  Requires OpenMW setting graphic herbalism = true (apply-openmw-user-config.ps1).
  See docs/00-download-links.md / docs/05-active-mods-and-load-order.md.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = "",
  [string]$ModName = "Graphic Herbalism",
  [string]$CoreFolder = "00 Core + Vanilla Meshes",
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "Graphic Herbalism*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "No Graphic Herbalism*.7z in $($p.Downloads). Stage from Downloads first (see docs/00-download-links.md)."
  }
  $Archive = $hit.FullName
}

$dest = Join-Path $p.MO2Mods $ModName
$sample = Join-Path $dest "meshes\f\flora_comberry_01.nif"
if ((Test-Path $sample) -and -not $Force) {
  Write-Host "SKIP Graphic Herbalism MO2 mod already present: $sample"
  Write-Host "Use -Force to reinstall from archive."
  $global:LASTEXITCODE = 0
  exit 0
}

$stage = Join-Path $p.Staging "graphic-herbalism"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Ensure-Directory $stage

Write-Host "Extracting: $Archive"
Invoke-7zExtract -Archive $Archive -Destination $stage -SevenZip $p.SevenZip

$srcCore = Join-Path $stage $CoreFolder
if (-not (Test-Path $srcCore)) {
  $found = Get-ChildItem $stage -Recurse -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -eq $CoreFolder } |
    Select-Object -First 1
  if ($found) { $srcCore = $found.FullName }
}
if (-not (Test-Path $srcCore)) {
  throw "Folder '$CoreFolder' not found inside $Archive."
}

if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Ensure-Directory $dest

Write-Host "Installing $CoreFolder -> $dest"
robocopy $srcCore $dest /E /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
if ($LASTEXITCODE -ge 8) {
  throw "robocopy failed installing Graphic Herbalism (code $LASTEXITCODE)"
}

if (-not (Test-Path $sample)) {
  throw "Install finished but sample missing: $sample"
}

function Ensure-ModlistEntry {
  param([string]$ModlistPath, [string]$Name)
  if (-not (Test-Path $ModlistPath)) { return }
  $lines = @(Get-Content $ModlistPath)
  $enabled = "+$Name"
  if ($lines | Where-Object { $_ -eq $enabled -or $_ -eq "-$Name" }) {
    $lines = $lines | ForEach-Object {
      if ($_ -eq "-$Name") { $enabled } else { $_ }
    }
  } else {
    $inserted = $false
    $new = New-Object System.Collections.Generic.List[string]
    foreach ($line in $lines) {
      if (-not $inserted -and $line -match '^\+') {
        $new.Add($enabled) | Out-Null
        $inserted = $true
      }
      $new.Add($line) | Out-Null
    }
    if (-not $inserted) { $new.Add($enabled) | Out-Null }
    $lines = $new
  }
  [System.IO.File]::WriteAllLines($ModlistPath, $lines)
}

Ensure-ModlistEntry -ModlistPath (Join-Path $p.ConfigRef "MO2-modlist.txt") -Name $ModName
Ensure-ModlistEntry -ModlistPath (Join-Path $p.ConfigRef "mo2-portable\profiles\Default\modlist.txt") -Name $ModName
$liveModlist = Join-Path $p.MO2 "profiles\Default\modlist.txt"
Ensure-ModlistEntry -ModlistPath $liveModlist -Name $ModName

Write-Host "Graphic Herbalism installed as MO2 mod: $dest"
Write-Host "Enabled in modlist. Re-run write-openmw-local-cfg.ps1 if local openmw.cfg is stale."
$global:LASTEXITCODE = 0
exit 0
