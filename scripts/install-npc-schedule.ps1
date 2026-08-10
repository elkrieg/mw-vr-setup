#Requires -Version 5.1
<#
.SYNOPSIS
  Install NPC Schedule as a portable MO2 mod from the staged Nexus rar.

.DESCRIPTION
  Expects NPC Schedule*.rar in local/downloads/ (Nexus mod 45525).
  Archive layout is Data Files\NPC_Schedule(beta).esp (+ readme); installer
  strips the Data Files\ prefix into local/MO2/mods/NPC Schedule/.

  Plugin: NPC_Schedule(beta).esp (see config-reference/MO2-loadorder.txt).
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$Archive = "",
  [string]$ModName = "NPC Schedule",
  [int]$NexusModId = 45525,
  [string]$ModVersion = "Beta3",
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

if (-not $Archive) {
  $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "NPC Schedule*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "No NPC Schedule*.rar in $($p.Downloads). Stage from Downloads first (see docs/00-download-links.md)."
  }
  $Archive = $hit.FullName
}
$Archive = (Resolve-Path $Archive).Path

$dest = Join-Path $p.MO2Mods $ModName
$sample = Join-Path $dest "NPC_Schedule(beta).esp"
$metaPath = Join-Path $dest "meta.ini"
$hasInstallMeta = $false
if (Test-Path $metaPath) {
  $metaRaw = Get-Content $metaPath -Raw -ErrorAction SilentlyContinue
  if ($metaRaw -match '(?m)^installationFile=.+') {
    $hasInstallMeta = $true
  }
}

if ((Test-Path $sample) -and $hasInstallMeta -and -not $Force) {
  Write-Host "SKIP NPC Schedule MO2 mod already installed from archive: $sample"
  Write-Host "Use -Force to reinstall from archive."
  $global:LASTEXITCODE = 0
  exit 0
}

$stage = Join-Path $p.Staging "npc-schedule"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Ensure-Directory $stage

Write-Host "Extracting: $Archive"
Invoke-7zExtract -Archive $Archive -Destination $stage -SevenZip $p.SevenZip

$srcRoot = $null
foreach ($c in @(
    (Join-Path $stage "Data Files"),
    $stage
  )) {
  if (Test-Path (Join-Path $c "NPC_Schedule(beta).esp")) {
    $srcRoot = $c
    break
  }
}
if (-not $srcRoot) {
  $found = Get-ChildItem $stage -Recurse -File -Filter "NPC_Schedule(beta).esp" -ErrorAction SilentlyContinue |
    Select-Object -First 1
  if ($found) { $srcRoot = $found.DirectoryName }
}
if (-not $srcRoot) {
  throw "NPC_Schedule(beta).esp not found inside $Archive (expected under Data Files\)."
}

if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Ensure-Directory $dest

Write-Host "Installing NPC Schedule -> $dest"
robocopy $srcRoot $dest /E /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
if ($LASTEXITCODE -ge 8) {
  throw "robocopy failed installing NPC Schedule (code $LASTEXITCODE)"
}

if (-not (Test-Path $sample)) {
  throw "Install finished but sample missing: $sample"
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

function Ensure-LoadorderEntry {
  param([string]$LoadorderPath, [string]$Plugin, [string]$AfterPlugin)
  if (-not (Test-Path $LoadorderPath)) { return }
  $lines = @(Get-Content $LoadorderPath)
  if ($lines | Where-Object { $_ -eq $Plugin }) { return }
  $new = New-Object System.Collections.Generic.List[string]
  $inserted = $false
  foreach ($line in $lines) {
    $new.Add($line) | Out-Null
    if (-not $inserted -and $line -eq $AfterPlugin) {
      $new.Add($Plugin) | Out-Null
      $inserted = $true
    }
  }
  if (-not $inserted) { $new.Add($Plugin) | Out-Null }
  [System.IO.File]::WriteAllLines($LoadorderPath, $new)
}

$plugin = "NPC_Schedule(beta).esp"
$after = "Better Balanced Combat.esp"

Ensure-ModlistEntry -ModlistPath (Join-Path $p.ConfigRef "MO2-modlist.txt") -Name $ModName
Ensure-ModlistEntry -ModlistPath (Join-Path $p.ConfigRef "mo2-portable\profiles\Default\modlist.txt") -Name $ModName
Ensure-ModlistEntry -ModlistPath (Join-Path $p.MO2 "profiles\Default\modlist.txt") -Name $ModName

Ensure-LoadorderEntry -LoadorderPath (Join-Path $p.ConfigRef "MO2-loadorder.txt") -Plugin $plugin -AfterPlugin $after
Ensure-LoadorderEntry -LoadorderPath (Join-Path $p.ConfigRef "mo2-portable\profiles\Default\loadorder.txt") -Plugin $plugin -AfterPlugin $after
Ensure-LoadorderEntry -LoadorderPath (Join-Path $p.MO2 "profiles\Default\loadorder.txt") -Plugin $plugin -AfterPlugin $after

Write-Host "NPC Schedule installed as MO2 mod: $dest"
Write-Host "Plugin $plugin enabled in loadorder (after $after)."
Write-Host "Re-run write-openmw-local-cfg.ps1 if local openmw.cfg is stale."
$global:LASTEXITCODE = 0
exit 0
