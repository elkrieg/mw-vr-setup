#Requires -Version 5.1
<#
.SYNOPSIS
  Build local/OpenMW-VR/openmw.cfg from config-reference + local MO2 mods.

.DESCRIPTION
  Uses config-reference/MO2-modlist.txt (+) for data= paths and
  MO2-loadorder.txt for content= (masters must be Morrowind, Tribunal, Bloodmoon).
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$MorrowindPath = "C:\Program Files (x86)\Steam\steamapps\common\Morrowind"
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot -MorrowindPath $MorrowindPath

$refExport = Join-Path $p.ConfigRef "openmw.cfg.mo2-export"
$loadorder = Join-Path $p.ConfigRef "MO2-loadorder.txt"
$modlist = Join-Path $p.ConfigRef "MO2-modlist.txt"
$outCfg = Join-Path $p.OpenMWVR "openmw.cfg"

if (-not (Test-Path $refExport)) { throw "Missing $refExport" }
if (-not (Test-Path (Join-Path $p.OpenMWVR "openmw_vr.exe"))) {
  throw "OpenMW-VR not installed at $($p.OpenMWVR)"
}
Ensure-Directory $p.MO2Overwrite

$out = New-Object System.Collections.Generic.List[string]
Get-Content $refExport | ForEach-Object {
  if ($_ -match '^(data|content)=') { return }
  $out.Add($_) | Out-Null
}

$out.Add(("data=`"{0}`"" -f (ConvertTo-FwdSlash $p.MorrowindData))) | Out-Null

$enabled = @(Get-EnabledModNamesFromModlist -ModlistPath $modlist)
[array]::Reverse($enabled)
foreach ($name in $enabled) {
  $modPath = Join-Path $p.MO2Mods $name
  if (-not (Test-Path $modPath)) {
    Write-Host "WARN missing mod folder: $name"
    continue
  }
  $out.Add(("data=`"{0}`"" -f (ConvertTo-FwdSlash $modPath))) | Out-Null
}
$out.Add(("data=`"{0}`"" -f (ConvertTo-FwdSlash $p.MO2Overwrite))) | Out-Null

Get-Content $loadorder |
  Where-Object { $_ -and ($_ -notmatch '^#') } |
  ForEach-Object { $out.Add("content=$_") | Out-Null }

[System.IO.File]::WriteAllLines($outCfg, $out)
Write-Host "Wrote $outCfg"
Get-Content $outCfg | Select-Object -Last 20 | ForEach-Object { Write-Host $_ }
