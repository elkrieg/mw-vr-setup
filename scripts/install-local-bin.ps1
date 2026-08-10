#Requires -Version 5.1
<#
.SYNOPSIS
  Create the only two launchers in local/bin/ as Windows shortcuts (.lnk)
  with the same icons as ModOrganizer.exe and openmw-launcher.exe.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot

$dst = Join-Path $p.RepoRoot "local\bin"
Ensure-Directory $dst

$mo2Exe = Join-Path $p.MO2 "ModOrganizer.exe"
$omwExe = Join-Path $p.OpenMWVR "openmw-launcher.exe"

if (-not (Test-Path $mo2Exe)) {
  throw "Missing $mo2Exe - run install-mo2.ps1 first."
}
if (-not (Test-Path $omwExe)) {
  throw "Missing $omwExe - run install-openmw-vr.ps1 first."
}

# Remove old stubs
@(
  "MO2.bat",
  "OpenMW-Launcher.bat",
  "OpenMW-VR.bat",
  "OpenMW-VR.lnk"
) | ForEach-Object {
  Remove-Item (Join-Path $dst $_) -Force -ErrorAction SilentlyContinue
}

# WScript.Shell needs STA; spawn a short helper so this works from any host.
$helper = @'
param($LinkPath, $TargetPath, $WorkingDirectory, $Description)
$w = New-Object -ComObject WScript.Shell
$s = $w.CreateShortcut($LinkPath)
$s.TargetPath = $TargetPath
$s.WorkingDirectory = $WorkingDirectory
$s.IconLocation = "$TargetPath,0"
$s.Description = $Description
$s.Save()
'@
$helperPath = Join-Path $env:TEMP "mw-vr-setup-mk-lnk.ps1"
Set-Content -Path $helperPath -Value $helper -Encoding ASCII

function New-ExeShortcut {
  param(
    [string]$LinkPath,
    [string]$TargetPath,
    [string]$WorkingDirectory,
    [string]$Description
  )
  & powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -File $helperPath `
    -LinkPath $LinkPath `
    -TargetPath $TargetPath `
    -WorkingDirectory $WorkingDirectory `
    -Description $Description
  if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
    throw "Failed creating shortcut: $LinkPath"
  }
  if (-not (Test-Path $LinkPath)) {
    throw "Shortcut not created: $LinkPath"
  }
}

New-ExeShortcut `
  -LinkPath (Join-Path $dst "MO2.lnk") `
  -TargetPath $mo2Exe `
  -WorkingDirectory $p.MO2 `
  -Description "Mod Organizer 2 (portable, this repo)"

New-ExeShortcut `
  -LinkPath (Join-Path $dst "OpenMW-Launcher.lnk") `
  -TargetPath $omwExe `
  -WorkingDirectory $p.OpenMWVR `
  -Description "OpenMW launcher"

Write-Host "Launchers (icons from executables):"
Write-Host "  $(Join-Path $dst 'MO2.lnk')"
Write-Host "  $(Join-Path $dst 'OpenMW-Launcher.lnk')"
