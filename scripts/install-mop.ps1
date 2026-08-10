#Requires -Version 5.1
<#
.SYNOPSIS
  Install Morrowind Optimization Patch (core only) from the staged Nexus 7z.

.DESCRIPTION
  MOP ships as BAIN packages. Default for this repo is **00 Core only**.

  Skipped unless explicitly requested:
    01 Lake Fjalding Anti-Suck   (adds Lake Fjalding Anti-Suck.ESP)
    02 Weapon Sheathing Patch
    03 Chuzei Fix                (adds chuzei_helm_no_neck.esp)
    04 Better Vanilla Textures
    05 Graphic Herbalism Patch   (Atlas already ships a GH patch)

  After core-only install, optional ESPs are removed from loadorder/plugins refs.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = "",
  [string]$ModName = "Morrowind Optimization Patch",
  [int]$NexusModId = 45384,
  [string]$ModVersion = "1.18.0",
  [switch]$IncludeLakeFjalding,
  [switch]$IncludeChuzeiFix,
  [switch]$IncludeWeaponSheathing,
  [switch]$IncludeBetterVanillaTextures,
  [switch]$IncludeGraphicHerbalismPatch,
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "Morrowind Optimization Patch*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "No Morrowind Optimization Patch*.7z in $($p.Downloads). Stage from Downloads first."
  }
  $Archive = $hit.FullName
}
$Archive = (Resolve-Path $Archive).Path

$dest = Join-Path $p.MO2Mods $ModName
$sample = Join-Path $dest "meshes"
$markerPath = Join-Path $dest "mw-vr-setup-mop.txt"
$metaPath = Join-Path $dest "meta.ini"

$packages = New-Object System.Collections.Generic.List[string]
$packages.Add("00 Core") | Out-Null
if ($IncludeLakeFjalding) { $packages.Add("01 Lake Fjalding Anti-Suck") | Out-Null }
if ($IncludeWeaponSheathing) { $packages.Add("02 Weapon Sheathing Patch") | Out-Null }
if ($IncludeChuzeiFix) { $packages.Add("03 Chuzei Fix") | Out-Null }
if ($IncludeBetterVanillaTextures) { $packages.Add("04 Better Vanilla Textures") | Out-Null }
if ($IncludeGraphicHerbalismPatch) { $packages.Add("05 Graphic Herbalism Patch") | Out-Null }

$pkgKey = ($packages -join "; ")
if ((Test-Path $markerPath) -and (Test-Path $sample) -and -not $Force) {
  $marker = Get-Content $markerPath -Raw -ErrorAction SilentlyContinue
  if ($marker -match [regex]::Escape("Packages=$pkgKey")) {
    Write-Host "SKIP MOP already installed ($pkgKey): $dest"
    Write-Host "Use -Force to reinstall from archive."
    $global:LASTEXITCODE = 0
    exit 0
  }
}

Write-Host "MOP packages: $pkgKey"
if (-not $IncludeLakeFjalding) { Write-Host "Skipping 01 Lake Fjalding Anti-Suck" }
if (-not $IncludeChuzeiFix) { Write-Host "Skipping 03 Chuzei Fix" }
if (-not $IncludeGraphicHerbalismPatch) { Write-Host "Skipping 05 Graphic Herbalism Patch (use Atlas GH patch)" }

$stage = Join-Path $p.Staging "mop"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Ensure-Directory $stage

Write-Host "Extracting: $Archive"
Invoke-7zExtract -Archive $Archive -Destination $stage -SevenZip $p.SevenZip

if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Ensure-Directory $dest

foreach ($pkg in $packages) {
  $src = Join-Path $stage $pkg
  if (-not (Test-Path $src)) {
    throw "BAIN package missing in archive: $pkg"
  }
  Write-Host "Merging package: $pkg"
  robocopy $src $dest /E /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
  if ($LASTEXITCODE -ge 8) {
    throw "robocopy failed merging $pkg (code $LASTEXITCODE)"
  }
}

if (-not (Test-Path $sample)) {
  throw "Install finished but meshes folder missing: $sample"
}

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
  'comments=Installed by install-mop.ps1 (00 Core only unless switches set)'
  'notes='
  'url=https://www.nexusmods.com/morrowind/mods/45384'
  'hasCustomURL=true'
  'converted=false'
  'validated=false'
  'endorsed=0'
  'tracked=0'
  ''
  '[installedFiles]'
  'size=0'
)
[System.IO.File]::WriteAllLines($metaPath, $metaLines)
[System.IO.File]::WriteAllLines($markerPath, @(
  "Packages=$pkgKey"
  "LakeFjalding=$IncludeLakeFjalding"
  "ChuzeiFix=$IncludeChuzeiFix"
  "WeaponSheathing=$IncludeWeaponSheathing"
  "BetterVanillaTextures=$IncludeBetterVanillaTextures"
  "GraphicHerbalismPatch=$IncludeGraphicHerbalismPatch"
))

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

function Remove-LoadorderPlugins {
  param([string]$LoadorderPath, [string[]]$Plugins)
  if (-not (Test-Path $LoadorderPath)) { return }
  $set = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
  foreach ($pl in $Plugins) { [void]$set.Add($pl) }
  $kept = @(Get-Content $LoadorderPath | Where-Object {
    $t = $_.Trim()
    if (-not $t -or $t.StartsWith('#')) { return $true }
    -not $set.Contains($t)
  })
  [System.IO.File]::WriteAllLines($LoadorderPath, $kept)
}

# Optional ESP plugins — drop from loadorder when those packages are not installed.
$optionalEsp = @()
if (-not $IncludeLakeFjalding) { $optionalEsp += "Lake Fjalding Anti-Suck.ESP" }
if (-not $IncludeChuzeiFix) { $optionalEsp += "chuzei_helm_no_neck.esp" }

Ensure-ModlistEntry -ModlistPath (Join-Path $p.ConfigRef "MO2-modlist.txt") -Name $ModName
Ensure-ModlistEntry -ModlistPath (Join-Path $p.ConfigRef "mo2-portable\profiles\Default\modlist.txt") -Name $ModName
Ensure-ModlistEntry -ModlistPath (Join-Path $p.MO2 "profiles\Default\modlist.txt") -Name $ModName

@(
  (Join-Path $p.ConfigRef "MO2-loadorder.txt")
  (Join-Path $p.ConfigRef "mo2-portable\profiles\Default\loadorder.txt")
  (Join-Path $p.MO2 "profiles\Default\loadorder.txt")
) | ForEach-Object { Remove-LoadorderPlugins -LoadorderPath $_ -Plugins $optionalEsp }

Write-Host "MOP installed as MO2 mod: $dest"
if ($optionalEsp.Count -gt 0) {
  Write-Host "Removed from loadorder: $($optionalEsp -join ', ')"
}
Write-Host "Re-run write-openmw-local-cfg.ps1 if local openmw.cfg is stale."
$global:LASTEXITCODE = 0
exit 0
