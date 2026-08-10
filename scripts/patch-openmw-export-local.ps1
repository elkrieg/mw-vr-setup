#Requires -Version 5.1
<#
.SYNOPSIS
  Patch local/MO2/plugins/OpenMWExport.py so Export always writes
  local/OpenMW-VR/openmw.cfg (isolated from Games/ global installs).
#>
param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

. (Join-Path $PSScriptRoot "_common.ps1")
$ErrorActionPreference = "Stop"
$p = Get-SetupPaths -RepoRoot $RepoRoot
$py = Join-Path $p.MO2Plugins "OpenMWExport.py"
if (-not (Test-Path $py)) {
  throw "Missing $py - run install-openmw-export-plugin.ps1 first."
}

$text = Get-Content $py -Raw
$marker = "mw-vr-setup isolation"
if ($text -match [regex]::Escape($marker)) {
  Write-Host "Already patched: $py"
  exit 0
}

$needle = "    def __getOpenMWConfigPath(self):`r`n        savedPath = Path(self.__organizer.pluginSetting"
if ($text -notmatch "def __getOpenMWConfigPath") {
  throw "Unexpected OpenMWExport.py - cannot patch"
}

$insert = @'
    def __getOpenMWConfigPath(self):
        # mw-vr-setup isolation: this plugin lives in local/MO2/plugins.
        # Always export to sibling local/OpenMW-VR/openmw.cfg (never Games/ or AppData MO2).
        forced = Path(__file__).resolve().parent.parent.parent / "OpenMW-VR" / "openmw.cfg"
        if forced.is_file():
            self.__organizer.setPluginSetting(OpenMWExportPlugin.__NAME, OpenMWExportPlugin.__CONFIG_PATH, str(forced))
            self.__organizer.setPluginSetting(OpenMWExportPlugin.__NAME, OpenMWExportPlugin.__ALWAYS_USE_THIS_CONFIG_PATH, True)
            return forced

        savedPath = Path(self.__organizer.pluginSetting
'@

# Normalize newlines for match
$norm = $text -replace "`r`n", "`n"
$old = "    def __getOpenMWConfigPath(self):`n        savedPath = Path(self.__organizer.pluginSetting"
if ($norm -notlike "*$old*") {
  throw "Could not find patch point in OpenMWExport.py"
}
$norm2 = $norm.Replace($old, ($insert -replace "`r`n", "`n"))
[System.IO.File]::WriteAllText($py, ($norm2 -replace "`n", "`r`n"))
Write-Host "Patched $py"
Write-Host "Export target: $(Join-Path $p.OpenMWVR 'openmw.cfg')"
