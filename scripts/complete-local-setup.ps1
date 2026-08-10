#Requires -Version 5.1
<#
.SYNOPSIS
  Orchestrate a full local/ setup rehearsal using the other scripts.

.DESCRIPTION
  1) download public engines (optional)
  2) stage archives from user Downloads (Nexus + Akella TES3Morrowind_s.zip)
  3) install OpenMW-VR + MO2
  4) bootstrap portable MO2 (portable.txt lock + profiles + ini)
  5) install + patch ModOrganizer-to-OpenMW export plugin
  6) sync mods from existing MO2 instance (or skip)
  7) install Akella (MO2 asset mod)
  8) write local openmw.cfg + apply user config/settings
  9) create local/bin MO2.lnk + OpenMW-Launcher.lnk

  User archives (Nexus + Akella) must already be available under -StageFrom (default ~/Downloads).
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
  [switch]$ForceAkella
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

if (-not $SkipDownload) {
  Invoke-Step "Download public engines" "download-public-engines.ps1" @{ RepoRoot = $RepoRoot }
}

Invoke-Step "Stage downloads" "stage-downloads.ps1" @{
  RepoRoot  = $RepoRoot
  SourceDir = $StageFrom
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
