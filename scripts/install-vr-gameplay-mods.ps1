#Requires -Version 5.1
<#
.SYNOPSIS
  Install OpenMW Impact Effects, Lua Physics, and Better VR Grabbing from staged archives.

.DESCRIPTION
  Flat OpenMW-Lua mods (*.omwscripts). Better VR Grabbing ships under a Better_VR_grabbing\
  wrapper folder — installer strips that to the MO2 mod root.

  Nexus:
    OpenMW Impact Effects  https://www.nexusmods.com/morrowind/mods/55508
    Lua Physics            https://www.nexusmods.com/morrowind/mods/56589
    Better VR Grabbing     https://www.nexusmods.com/morrowind/mods/59005
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [switch]$SkipImpactEffects,
  [switch]$SkipLuaPhysics,
  [switch]$SkipBetterVrGrabbing,
  [switch]$Force
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
Ensure-Directory $p.MO2Mods

function Find-StagedArchive {
  param([string[]]$Patterns)
  foreach ($pat in $Patterns) {
    $hit = Get-ChildItem $p.Downloads -File -ErrorAction SilentlyContinue |
      Where-Object { $_.Name -like $pat } |
      Sort-Object LastWriteTime -Descending |
      Select-Object -First 1
    if ($hit) { return $hit.FullName }
  }
  return $null
}

function Ensure-ModlistEntry {
  param([string]$ModlistPath, [string]$Name, [switch]$AtTop)
  if (-not (Test-Path $ModlistPath)) { return }
  $lines = @(Get-Content $ModlistPath)
  $enabled = "+$Name"
  if ($lines | Where-Object { $_ -eq $enabled -or $_ -eq "-$Name" }) {
    $lines = $lines | ForEach-Object {
      if ($_ -eq "-$Name") { $enabled } else { $_ }
    }
    # Move to top of enabled block if requested
    if ($AtTop) {
      $lines = @($lines | Where-Object { $_ -ne $enabled })
      $new = New-Object System.Collections.Generic.List[string]
      $inserted = $false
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

function Install-FlatOmwMod {
  param(
    [string]$ModName,
    [int]$NexusModId,
    [string]$ModVersion,
    [string]$SampleRelative,
    [string[]]$ArchivePatterns,
    [string]$WrapperFolder = "",
    [string]$Url = ""
  )

  $archive = Find-StagedArchive -Patterns $ArchivePatterns
  if (-not $archive) {
    throw "No archive matching $($ArchivePatterns -join ', ') in $($p.Downloads). Stage from Downloads first."
  }
  $archive = (Resolve-Path $archive).Path

  $dest = Join-Path $p.MO2Mods $ModName
  $sample = Join-Path $dest $SampleRelative
  $metaPath = Join-Path $dest "meta.ini"
  $hasMeta = (Test-Path $metaPath) -and ((Get-Content $metaPath -Raw) -match '(?m)^installationFile=.+')
  if ((Test-Path $sample) -and $hasMeta -and -not $Force) {
    Write-Host "SKIP $ModName already installed: $sample"
    return
  }

  $stage = Join-Path $p.Staging ("flat-" + ($ModName -replace '[^\w]+', '-').ToLowerInvariant())
  if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
  Ensure-Directory $stage

  Write-Host "Extracting: $archive"
  Invoke-7zExtract -Archive $archive -Destination $stage -SevenZip $p.SevenZip

  $srcRoot = $stage
  if ($WrapperFolder) {
    $wrapped = Join-Path $stage $WrapperFolder
    if (Test-Path $wrapped) {
      $srcRoot = $wrapped
    }
  }
  if (-not (Test-Path (Join-Path $srcRoot $SampleRelative))) {
    $found = Get-ChildItem $stage -Recurse -File -Filter (Split-Path $SampleRelative -Leaf) -ErrorAction SilentlyContinue |
      Select-Object -First 1
    if ($found) { $srcRoot = $found.DirectoryName }
  }
  if (-not (Test-Path (Join-Path $srcRoot $SampleRelative))) {
    throw "$SampleRelative not found inside $archive"
  }

  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
  Ensure-Directory $dest
  Write-Host "Installing $ModName -> $dest"
  robocopy $srcRoot $dest /E /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
  if ($LASTEXITCODE -ge 8) {
    throw "robocopy failed for $ModName (code $LASTEXITCODE)"
  }
  if (-not (Test-Path $sample)) {
    throw "Install finished but sample missing: $sample"
  }

  $installFileFwd = $archive -replace '\\', '/'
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
    'comments=Installed by install-vr-gameplay-mods.ps1'
    'notes='
    $(if ($Url) { "url=$Url" } else { 'url=' })
    $(if ($Url) { 'hasCustomURL=true' } else { 'hasCustomURL=false' })
    'converted=false'
    'validated=false'
    'endorsed=0'
    'tracked=0'
    ''
    '[installedFiles]'
    'size=0'
  )
  [System.IO.File]::WriteAllLines($metaPath, $metaLines)

  foreach ($ml in @(
      (Join-Path $p.ConfigRef "MO2-modlist.txt")
      (Join-Path $p.ConfigRef "mo2-portable\profiles\Default\modlist.txt")
      (Join-Path $p.MO2 "profiles\Default\modlist.txt")
    )) {
    Ensure-ModlistEntry -ModlistPath $ml -Name $ModName -AtTop
  }

  Write-Host "OK $ModName"
}

if (-not $SkipImpactEffects) {
  Install-FlatOmwMod `
    -ModName "OpenMW Impact Effects" `
    -NexusModId 55508 `
    -ModVersion "1.08" `
    -SampleRelative "Impact Effects.omwscripts" `
    -ArchivePatterns @("OpenMW Impact Effects*") `
    -Url "https://www.nexusmods.com/morrowind/mods/55508"
}

if (-not $SkipLuaPhysics) {
  Install-FlatOmwMod `
    -ModName "Lua Physics" `
    -NexusModId 56589 `
    -ModVersion "1.2" `
    -SampleRelative "LuaPhysicsEngine.omwscripts" `
    -ArchivePatterns @("Lua Physics*") `
    -Url "https://www.nexusmods.com/morrowind/mods/56589"
}

if (-not $SkipBetterVrGrabbing) {
  Install-FlatOmwMod `
    -ModName "Better VR Grabbing Update" `
    -NexusModId 59005 `
    -ModVersion "01" `
    -SampleRelative "BVR_grabbing.omwscripts" `
    -ArchivePatterns @("Better VR Grabbing*") `
    -WrapperFolder "Better_VR_grabbing" `
    -Url "https://www.nexusmods.com/morrowind/mods/59005"
}

Write-Host "VR gameplay Lua mods done. Re-run write-openmw-local-cfg.ps1 if local openmw.cfg is stale."
$global:LASTEXITCODE = 0
exit 0
