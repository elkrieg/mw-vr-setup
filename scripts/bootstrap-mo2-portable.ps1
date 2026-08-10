#Requires -Version 5.1
<#
.SYNOPSIS
  Apply committed portable MO2 templates into local/MO2/.
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$MorrowindPath = "C:\Program Files (x86)\Steam\steamapps\common\Morrowind"
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot -MorrowindPath $MorrowindPath
$tmplRoot = Join-Path $p.ConfigRef "mo2-portable"
$exe = Join-Path $p.MO2 "ModOrganizer.exe"

if (-not (Test-Path $exe)) {
  throw "MO2 not installed at $($p.MO2) - run install-mo2.ps1 first."
}
if (-not (Test-Path $MorrowindPath)) {
  throw "Morrowind not found at $MorrowindPath - pass -MorrowindPath"
}
if (-not (Test-Path $tmplRoot)) {
  throw "Missing templates: $tmplRoot"
}

@(
  $p.MO2Mods,
  (Join-Path $p.MO2 "downloads"),
  $p.MO2Overwrite,
  (Join-Path $p.MO2 "logs"),
  (Join-Path $p.MO2 "crashDumps"),
  (Join-Path $p.MO2 "profiles\Default")
) | ForEach-Object { Ensure-Directory $_ }

Copy-Item (Join-Path $tmplRoot "Launch MO2 (portable).bat") $p.MO2 -Force
Copy-Item (Join-Path $tmplRoot "profiles\Default\*") (Join-Path $p.MO2 "profiles\Default") -Force
Copy-Item (Join-Path $p.ConfigRef "MO2-modlist.txt") (Join-Path $p.MO2 "profiles\Default\modlist.txt") -Force
Copy-Item (Join-Path $p.ConfigRef "MO2-loadorder.txt") (Join-Path $p.MO2 "profiles\Default\loadorder.txt") -Force
Copy-Item (Join-Path $p.ConfigRef "MO2-plugins.txt") (Join-Path $p.MO2 "profiles\Default\plugins.txt") -Force

# Lock this install to its portable instance (ignores AppData "Morrowind" global).
Set-Content -Path (Join-Path $p.MO2 "portable.txt") -Value "mw-vr-setup portable lock" -Encoding ascii

$oldIni = Join-Path $env:LOCALAPPDATA "ModOrganizer\Morrowind\profiles\Default\Morrowind.ini"
$profileIni = Join-Path $p.MO2 "profiles\Default\Morrowind.ini"
if ((Test-Path $oldIni) -and -not (Test-Path $profileIni)) {
  Copy-Item $oldIni $profileIni -Force
}

$repoFwd = ConvertTo-FwdSlash $p.RepoRoot
$repoEsc = ConvertTo-IniEscaped $p.RepoRoot
$mwFwd = ConvertTo-FwdSlash $MorrowindPath
$mwEsc = (ConvertTo-IniEscaped $MorrowindPath).ToLowerInvariant()

$template = Get-Content (Join-Path $tmplRoot "ModOrganizer.ini.template") -Raw
$ini = $template `
  -replace '__REPO_FWD__', $repoFwd `
  -replace '__REPO_ESCAPED__', $repoEsc `
  -replace '__MORROWIND_FWD__', $mwFwd `
  -replace '__MORROWIND_ESCAPED__', $mwEsc

[System.IO.File]::WriteAllText((Join-Path $p.MO2 "ModOrganizer.ini"), $ini)

$omwTmpl = Join-Path $p.ConfigRef "openmw-vr"
if ((Test-Path (Join-Path $p.OpenMWVR "openmw_vr.exe")) -and (Test-Path $omwTmpl)) {
  Copy-Item (Join-Path $omwTmpl "*.bat") $p.OpenMWVR -Force
}

Write-Host "Portable MO2 instance configured at:"
Write-Host "  $($p.MO2)"
Write-Host "Game path:"
Write-Host "  $MorrowindPath"
Write-Host "OpenMW export target:"
Write-Host "  $(Join-Path $p.OpenMWVR 'openmw.cfg')"
Write-Host "Locked portable via portable.txt"
