#Requires -Version 5.1
<#
.SYNOPSIS
  Install Smart Ammo for OpenMW-Lua as a portable MO2 mod from the staged Nexus zip.

.DESCRIPTION
  Expects Smart Ammo*.zip in local/downloads/ (staged from Nexus).
  Extracts archive root into local/MO2/mods/Smart Ammo for OpenMW-Lua/ and writes
  a Nexus-style meta.ini (installationFile=...) so MO2 treats it as a real install
  (avoids the "No valid game data" state left by robocopy sync from another instance).

  Local openmw.cfg must include data= for this mod and content=smart-ammo.omwscripts
  (write-openmw-local-cfg.ps1). See docs/05-active-mods-and-load-order.md.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = "",
  [string]$ModName = "Smart Ammo for OpenMW-Lua",
  [int]$NexusModId = 51274,
  [string]$ModVersion = "1.1",
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "Smart Ammo*" -and $_.Extension -match '\.(zip|7z)$' } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "No Smart Ammo*.zip in $($p.Downloads). Stage from Downloads first (see docs/00-download-links.md)."
  }
  $Archive = $hit.FullName
}
$Archive = (Resolve-Path $Archive).Path

$dest = Join-Path $p.MO2Mods $ModName
$sample = Join-Path $dest "smart-ammo.omwscripts"
$metaPath = Join-Path $dest "meta.ini"
$hasInstallMeta = $false
if (Test-Path $metaPath) {
  $metaRaw = Get-Content $metaPath -Raw -ErrorAction SilentlyContinue
  if ($metaRaw -match '(?m)^installationFile=.+') {
    $hasInstallMeta = $true
  }
}

if ((Test-Path $sample) -and $hasInstallMeta -and -not $Force) {
  Write-Host "SKIP Smart Ammo MO2 mod already installed from archive: $sample"
  Write-Host "Use -Force to reinstall from archive."
  $global:LASTEXITCODE = 0
  exit 0
}

$stage = Join-Path $p.Staging "smart-ammo"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Ensure-Directory $stage

Write-Host "Extracting: $Archive"
Invoke-7zExtract -Archive $Archive -Destination $stage -SevenZip $p.SevenZip

# Archive root is the mod root (smart-ammo.omwscripts at top level).
$srcRoot = $stage
if (-not (Test-Path (Join-Path $srcRoot "smart-ammo.omwscripts"))) {
  $found = Get-ChildItem $stage -Recurse -File -Filter "smart-ammo.omwscripts" -ErrorAction SilentlyContinue |
    Select-Object -First 1
  if ($found) {
    $srcRoot = $found.DirectoryName
  }
}
if (-not (Test-Path (Join-Path $srcRoot "smart-ammo.omwscripts"))) {
  throw "smart-ammo.omwscripts not found inside $Archive."
}

if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Ensure-Directory $dest

Write-Host "Installing Smart Ammo -> $dest"
robocopy $srcRoot $dest /E /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
if ($LASTEXITCODE -ge 8) {
  throw "robocopy failed installing Smart Ammo (code $LASTEXITCODE)"
}

if (-not (Test-Path $sample)) {
  throw "Install finished but sample missing: $sample"
}

# MO2-style meta so the left pane treats this as a Nexus install (not a bare folder copy).
$installFileFwd = $Archive -replace '\\', '/'
$metaLines = @(
  '[General]'
  'gameName=Morrowind'
  "modid=$NexusModId"
  "version=$ModVersion"
  "newestVersion=$ModVersion"
  'category="-1,"'
  'nexusFileStatus=1'
  "installationFile=$installFileFwd"
  'repository=Nexus'
  'ignoredVersion='
  'comments='
  'notes='
  'url='
  'hasCustomURL=false'
  'converted=false'
  'validated=false'
  'endorsed=0'
  'tracked=0'
  ''
  '[installedFiles]'
  'size=0'
)
[System.IO.File]::WriteAllLines($metaPath, $metaLines)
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

Write-Host "Smart Ammo installed as MO2 mod: $dest"
Write-Host "meta.ini installationFile=$Archive"
Write-Host "Enabled in modlist. Re-run write-openmw-local-cfg.ps1 if local openmw.cfg is stale."
$global:LASTEXITCODE = 0
exit 0
