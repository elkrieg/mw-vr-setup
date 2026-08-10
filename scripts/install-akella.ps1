#Requires -Version 5.1
<#
.SYNOPSIS
  Install Akella as a portable MO2 asset mod (Sound/Vo only).

.DESCRIPTION
  Expects TES3Morrowind_s.zip in local/downloads/.
  Extracts and installs into local/MO2/mods/Akella/ with layout:
    Sound/Vo/...
  (strips the archive's Data Files/ prefix; skips Video/ and other junk).

  OpenMW loads it like any other mod via MO2 Export data= paths — no Steam
  Data Files overwrite needed. See docs/01-akella.md.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = "",
  [string]$ModName = "Akella",
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -ieq "TES3Morrowind_s.zip" } |
    Select-Object -First 1
  if (-not $hit) {
    throw "No TES3Morrowind_s.zip in $($p.Downloads). Stage from Downloads first (see docs/00-download-links.md)."
  }
  $Archive = $hit.FullName
}

$dest = Join-Path $p.MO2Mods $ModName
$sample = Join-Path $dest "Sound\Vo\a\f\Hlo_AF000a.mp3"
if ((Test-Path $sample) -and -not $Force) {
  Write-Host "SKIP Akella MO2 mod already present: $sample"
  Write-Host "Use -Force to reinstall from archive."
  $global:LASTEXITCODE = 0
  exit 0
}

$stage = Join-Path $p.Staging "TES3Morrowind_s"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Ensure-Directory $stage

Write-Host "Extracting: $Archive"
Invoke-7zExtract -Archive $Archive -Destination $stage -SevenZip $p.SevenZip

$srcSound = $null
$candidates = @(
  (Join-Path $stage "Data Files\Sound"),
  (Join-Path $stage "Sound")
)
foreach ($c in $candidates) {
  if (Test-Path (Join-Path $c "Vo")) {
    $srcSound = $c
    break
  }
}
if (-not $srcSound) {
  $found = Get-ChildItem $stage -Recurse -Directory -Filter "Sound" -ErrorAction SilentlyContinue |
    Where-Object { Test-Path (Join-Path $_.FullName "Vo") } |
    Select-Object -First 1
  if ($found) { $srcSound = $found.FullName }
}
if (-not $srcSound) {
  throw "Sound/Vo not found inside $Archive (expected Data Files/Sound/Vo/)."
}

if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Ensure-Directory $dest
$destSound = Join-Path $dest "Sound"
Ensure-Directory $destSound

Write-Host "Installing Sound/Vo -> $destSound"
robocopy $srcSound $destSound /E /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
if ($LASTEXITCODE -ge 8) {
  throw "robocopy failed installing Akella Sound (code $LASTEXITCODE)"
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

Write-Host "Akella installed as MO2 mod: $dest"
Write-Host "Enabled in modlist. Re-run write-openmw-local-cfg.ps1 if local openmw.cfg is stale."
$global:LASTEXITCODE = 0
exit 0
