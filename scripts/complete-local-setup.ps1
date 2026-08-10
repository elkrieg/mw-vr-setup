#Requires -Version 5.1
<#
.SYNOPSIS
  Orchestrate a full local/ setup rehearsal using the other scripts.

.DESCRIPTION
  1) stage archives from user Downloads (engines + Nexus + Akella) — primary
  2) resolve public engines: download ONLY if still missing after stage (backup)
  3) install OpenMW-VR + MO2
  4) bootstrap portable MO2 (portable.txt lock + profiles + ini)
  5) install + patch ModOrganizer-to-OpenMW export plugin
  6) sync mods from existing MO2 instance (or skip)
  7) install Akella (MO2 asset mod)
  8) install Graphic Herbalism from staged archive if missing after sync
  9) install Smart Ammo from staged archive (Nexus zip + meta.ini; not robocopy-only)
  10) install NPC Schedule from staged archive (strip Data Files\)
  11) install Project Atlas from BAIN packages (no Glow in the Dahrk patch by default)
  12) install Morrowind Optimization Patch (00 Core only by default)
  13) install VR gameplay Lua mods (Impact Effects, Lua Physics, Better VR Grabbing)
  14) write local openmw.cfg + apply user config/settings
  15) create local/bin MO2.lnk + OpenMW-Launcher.lnk

  User archives (engines + Nexus + Akella) should already be under -StageFrom (default ~/Downloads).
  MorrowindPath: pass explicitly or ensure local/morrowind-path.txt exists (agent resolves / asks).
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$MorrowindPath,
  [string]$StageFrom = (Join-Path $env:USERPROFILE "Downloads"),
  [string]$SourceMods = (Join-Path $env:LOCALAPPDATA "ModOrganizer\Morrowind\mods"),
  [switch]$SkipDownload,
  [switch]$SkipModSync,
  [switch]$ForceModSync,
  [switch]$SkipAkella,
  [switch]$ForceAkella,
  [switch]$SkipGraphicHerbalism,
  [switch]$ForceGraphicHerbalism,
  [switch]$SkipSmartAmmo,
  [switch]$ForceSmartAmmo,
  [switch]$SkipNpcSchedule,
  [switch]$ForceNpcSchedule,
  [switch]$SkipProjectAtlas,
  [switch]$ForceProjectAtlas,
  [switch]$SkipMop,
  [switch]$ForceMop,
  [switch]$SkipVrGameplayMods,
  [switch]$ForceVrGameplayMods
)

$ErrorActionPreference = "Stop"
$here = $PSScriptRoot
. (Join-Path $here "_common.ps1")
if ($MorrowindPath) {
  $MorrowindPath = Save-MorrowindPath -RepoRoot $RepoRoot -MorrowindPath $MorrowindPath
} else {
  $MorrowindPath = Resolve-MorrowindPath -RepoRoot $RepoRoot
}
Write-Host "Morrowind: $MorrowindPath"

function Invoke-Step {
  param([string]$Name, [string]$File, [hashtable]$StepArgs = @{})
  Write-Host ""
  Write-Host "=== $Name ==="
  # Clear leftover native exit codes (e.g. robocopy 0-7 = success)
  $global:LASTEXITCODE = 0
  & (Join-Path $here $File) @StepArgs
  if ($null -ne $LASTEXITCODE -and $LASTEXITCODE -ne 0) {
    throw "Step failed: $File (exit $LASTEXITCODE)"
  }
}

# Primary: copy whatever the user already put in Downloads (incl. engines).
Invoke-Step "Stage downloads" "stage-downloads.ps1" @{
  RepoRoot  = $RepoRoot
  SourceDir = $StageFrom
}

# Backup only: fetch OpenMW-VR / MO2 if still missing after stage.
if (-not $SkipDownload) {
  Invoke-Step "Resolve public engines (fallback if missing)" "download-public-engines.ps1" @{
    RepoRoot = $RepoRoot
  }
}

Invoke-Step "Install OpenMW-VR" "install-openmw-vr.ps1" @{ RepoRoot = $RepoRoot }
Invoke-Step "Install MO2" "install-mo2.ps1" @{ RepoRoot = $RepoRoot }
Invoke-Step "Bootstrap portable MO2" "bootstrap-mo2-portable.ps1" @{
  RepoRoot      = $RepoRoot
  MorrowindPath = $MorrowindPath
}

Invoke-Step "OpenMW export plugin + local patch" "install-openmw-export-plugin.ps1" @{
  RepoRoot = $RepoRoot
}

if (-not $SkipModSync) {
  if (Test-Path $SourceMods) {
    $syncArgs = @{
      RepoRoot   = $RepoRoot
      SourceMods = $SourceMods
    }
    if ($ForceModSync) { $syncArgs.Force = $true }
    Invoke-Step "Sync mods from instance" "sync-mods-from-instance.ps1" $syncArgs
  } else {
    Write-Host "WARN no SourceMods at $SourceMods - install mods into local/MO2/mods manually"
  }
}

if (-not $SkipAkella) {
  try {
    $akellaArgs = @{
      RepoRoot = $RepoRoot
    }
    if ($ForceAkella) { $akellaArgs.Force = $true }
    Invoke-Step "Akella (MO2 mod)" "install-akella.ps1" $akellaArgs
  } catch {
    Write-Host "WARN akella: $($_.Exception.Message)"
    Write-Host "Place TES3Morrowind_s.zip in Downloads / local/downloads and re-run install-akella.ps1"
  }
}

if (-not $SkipGraphicHerbalism) {
  try {
    $ghArgs = @{
      RepoRoot = $RepoRoot
    }
    if ($ForceGraphicHerbalism) { $ghArgs.Force = $true }
    Invoke-Step "Graphic Herbalism (MO2 mod)" "install-graphic-herbalism.ps1" $ghArgs
  } catch {
    Write-Host "WARN graphic herbalism: $($_.Exception.Message)"
    Write-Host "Place Graphic Herbalism*.7z in Downloads / local/downloads and re-run install-graphic-herbalism.ps1"
  }
}

if (-not $SkipSmartAmmo) {
  try {
    $saArgs = @{
      RepoRoot = $RepoRoot
    }
    if ($ForceSmartAmmo) { $saArgs.Force = $true }
    Invoke-Step "Smart Ammo (MO2 mod)" "install-smart-ammo.ps1" $saArgs
  } catch {
    Write-Host "WARN smart ammo: $($_.Exception.Message)"
    Write-Host "Place Smart Ammo*.zip in Downloads / local/downloads and re-run install-smart-ammo.ps1"
  }
}

if (-not $SkipNpcSchedule) {
  try {
    $nsArgs = @{
      RepoRoot = $RepoRoot
    }
    if ($ForceNpcSchedule) { $nsArgs.Force = $true }
    Invoke-Step "NPC Schedule (MO2 mod)" "install-npc-schedule.ps1" $nsArgs
  } catch {
    Write-Host "WARN npc schedule: $($_.Exception.Message)"
    Write-Host "Place NPC Schedule*.rar in Downloads / local/downloads and re-run install-npc-schedule.ps1"
  }
}

if (-not $SkipProjectAtlas) {
  try {
    $paArgs = @{
      RepoRoot = $RepoRoot
    }
    if ($ForceProjectAtlas) { $paArgs.Force = $true }
    Invoke-Step "Project Atlas (MO2 mod, no GITD)" "install-project-atlas.ps1" $paArgs
  } catch {
    Write-Host "WARN project atlas: $($_.Exception.Message)"
    Write-Host "Place Project Atlas*.7z in Downloads / local/downloads and re-run install-project-atlas.ps1"
  }
}

if (-not $SkipMop) {
  try {
    $mopArgs = @{
      RepoRoot = $RepoRoot
    }
    if ($ForceMop) { $mopArgs.Force = $true }
    Invoke-Step "Morrowind Optimization Patch (core only)" "install-mop.ps1" $mopArgs
  } catch {
    Write-Host "WARN mop: $($_.Exception.Message)"
    Write-Host "Place Morrowind Optimization Patch*.7z in Downloads / local/downloads and re-run install-mop.ps1"
  }
}

if (-not $SkipVrGameplayMods) {
  try {
    $vrArgs = @{
      RepoRoot = $RepoRoot
    }
    if ($ForceVrGameplayMods) { $vrArgs.Force = $true }
    Invoke-Step "VR gameplay Lua mods" "install-vr-gameplay-mods.ps1" $vrArgs
  } catch {
    Write-Host "WARN vr gameplay mods: $($_.Exception.Message)"
    Write-Host "Place Impact Effects / Lua Physics / Better VR Grabbing archives in Downloads and re-run install-vr-gameplay-mods.ps1"
  }
}

Invoke-Step "Write local openmw.cfg" "write-openmw-local-cfg.ps1" @{
  RepoRoot      = $RepoRoot
  MorrowindPath = $MorrowindPath
}

Invoke-Step "Apply user OpenMW config" "apply-openmw-user-config.ps1" @{
  RepoRoot      = $RepoRoot
  MorrowindPath = $MorrowindPath
}

Invoke-Step "local/bin launchers" "install-local-bin.ps1" @{
  RepoRoot = $RepoRoot
}

Write-Host ""
Write-Host "COMPLETE"
Write-Host "Launch MO2:  $RepoRoot\local\bin\MO2.lnk"
Write-Host "Launch MW:   $RepoRoot\local\bin\OpenMW-Launcher.lnk"
Write-Host "Local openmw.cfg already written by write-openmw-local-cfg.ps1."
