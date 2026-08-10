#Requires -Version 5.1
<#
.SYNOPSIS
  Install Project Atlas as a portable MO2 mod from the staged Nexus 7z (BAIN packages).

.DESCRIPTION
  Atlas ships as numbered BAIN/FOMOD packages. The MO2 wizard can merge
  "06 Glow in the Dahrk Patch" into the same mod folder — that cannot be toggled
  off later and breaks textures if Glow in the Dahrk is not installed.

  Default packages (this repo / OpenMW-VR vanilla-ish):
    00 Core
    01 Textures - Vanilla
    07 Graphic Herbalism Patch   (we ship Graphic Herbalism)

  Explicitly never installed:
    06 Glow in the Dahrk Patch   (this setup does not use Glow in the Dahrk)

  Also skipped: 08 ILFAS, 09 BC Mushrooms variants, smoothed optionals (02-05) unless -IncludeSmoothed.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = "",
  [string]$ModName = "Project Atlas",
  [ValidateSet("Vanilla", "MET", "Intelligent Textures")]
  [string]$TexturePack = "Vanilla",
  [int]$NexusModId = 45399,
  [string]$ModVersion = "0.7.5",
  [switch]$IncludeGraphicHerbalismPatch,
  [switch]$SkipGraphicHerbalismPatch,
  [switch]$IncludeSmoothed,
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

# Default: include GH patch unless caller disables it (we install Graphic Herbalism).
if (-not $PSBoundParameters.ContainsKey("IncludeGraphicHerbalismPatch") -and -not $SkipGraphicHerbalismPatch) {
  $IncludeGraphicHerbalismPatch = $true
}
if ($SkipGraphicHerbalismPatch) {
  $IncludeGraphicHerbalismPatch = $false
}

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "Project Atlas*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "No Project Atlas*.7z in $($p.Downloads). Stage from Downloads first (see docs/00-download-links.md)."
  }
  $Archive = $hit.FullName
}
$Archive = (Resolve-Path $Archive).Path

$dest = Join-Path $p.MO2Mods $ModName
$sample = Join-Path $dest "Meshes"
$metaPath = Join-Path $dest "meta.ini"
$markerPath = Join-Path $dest "mw-vr-setup-atlas.txt"
if ((Test-Path $markerPath) -and (Test-Path $sample) -and -not $Force) {
  $marker = Get-Content $markerPath -Raw -ErrorAction SilentlyContinue
  if ($marker -match 'GlowInTheDahrk=False' -and $marker -match 'Packages=') {
    Write-Host "SKIP Project Atlas already installed: $dest"
    Write-Host "Use -Force to reinstall from archive."
    $global:LASTEXITCODE = 0
    exit 0
  }
}

$texFolder = switch ($TexturePack) {
  "Vanilla" { "01 Textures - Vanilla" }
  "MET" { "01 Textures - MET" }
  "Intelligent Textures" { "01 Textures - Intelligent Textures" }
}

$packages = New-Object System.Collections.Generic.List[string]
$packages.Add("00 Core") | Out-Null
$packages.Add($texFolder) | Out-Null
if ($IncludeGraphicHerbalismPatch) {
  $packages.Add("07 Graphic Herbalism Patch") | Out-Null
}
Write-Host "Never installing 06 Glow in the Dahrk Patch."
if ($IncludeSmoothed) {
  @(
    "02 Urns - Smoothed",
    "03 Redware - Smoothed",
    "04 Emperor Parasols - Smoothed",
    "05 Wood Poles - Hi-Res Texture"
  ) | ForEach-Object { $packages.Add($_) | Out-Null }
}

$stage = Join-Path $p.Staging "project-atlas"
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
  throw "Install finished but Meshes folder missing: $sample"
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
  'comments=Installed by install-project-atlas.ps1 (never includes Glow in the Dahrk)'
  'notes='
  'url=https://www.nexusmods.com/morrowind/mods/45399'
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

$markerLines = @(
  "TexturePack=$TexturePack"
  "GlowInTheDahrk=False"
  "GraphicHerbalismPatch=$IncludeGraphicHerbalismPatch"
  "Smoothed=$IncludeSmoothed"
  "Packages=$($packages -join '; ')"
)
[System.IO.File]::WriteAllLines($markerPath, $markerLines)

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
Ensure-ModlistEntry -ModlistPath (Join-Path $p.MO2 "profiles\Default\modlist.txt") -Name $ModName

Write-Host "Project Atlas installed as MO2 mod: $dest"
Write-Host "Packages: $($packages -join ', ')"
Write-Host "Re-run write-openmw-local-cfg.ps1 if local openmw.cfg is stale."
$global:LASTEXITCODE = 0
exit 0
