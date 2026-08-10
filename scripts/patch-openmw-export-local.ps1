#Requires -Version 5.1
<#
.SYNOPSIS
  Patch local/MO2/plugins/OpenMWExport.py for this repo:

  1) Always export to local/OpenMW-VR/openmw.cfg (isolation)
  2) Write content= from profile loadorder.txt + active-mod *.omwscripts
     (MO2 pluginList / empty plugins.txt drops most plugins + Smart Ammo)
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

function Get-PyNorm {
  (Get-Content $py -Raw) -replace "`r`n", "`n"
}

function Set-PyNorm([string]$Norm) {
  [System.IO.File]::WriteAllText($py, ($Norm -replace "`n", "`r`n"))
}

$norm = Get-PyNorm

# --- Patch 1: force export path ---
$isoMarker = "mw-vr-setup isolation"
if ($norm -notmatch [regex]::Escape($isoMarker)) {
  $old = "    def __getOpenMWConfigPath(self):`n        savedPath = Path(self.__organizer.pluginSetting"
  if ($norm -notlike "*$old*") {
    throw "Could not find isolation patch point in OpenMWExport.py"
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
  $norm = $norm.Replace($old, ($insert -replace "`r`n", "`n"))
  Write-Host "Applied isolation patch"
} else {
  Write-Host "SKIP isolation patch (already present)"
}

# --- Patch 2: content from loadorder + omwscripts ---
$contentMarker = "mw-vr-setup content from loadorder"
if ($norm -match [regex]::Escape($contentMarker)) {
  Write-Host "SKIP content patch (already present)"
} else {
  $oldContent = @'
            # write out content (plugin) files
            # order content files by load order
            loadOrder = {}
            for plugin in self.__organizer.pluginList().pluginNames():
                loadIndex = self.__organizer.pluginList().loadOrder(plugin)
                if loadIndex >= 0:
                    loadOrder[loadIndex] = plugin
            # actually write out the list
            for pluginIndex in range(len(loadOrder)):
                openmwcfg.write("content=" + loadOrder[pluginIndex] + "\n")
'@
  $oldContent = ($oldContent -replace "`r`n", "`n").TrimEnd()
  # Tolerate blank line with spaces before the content block
  $idx = $norm.IndexOf($oldContent)
  if ($idx -lt 0) {
    throw "Could not find content-export patch point in OpenMWExport.py"
  }
  $newContent = @'
            # mw-vr-setup content from loadorder:
            # Prefer profile loadorder.txt over pluginList(). Morrowind profiles often have
            # an empty plugins.txt, so Export previously dropped most content= lines and
            # never wrote *.omwscripts (Smart Ammo).
            profileDir = Path(self.__organizer.profile().absolutePath())
            loadorderPath = profileDir / "loadorder.txt"
            written = set()
            if loadorderPath.is_file():
                for raw in loadorderPath.read_text(encoding="utf-8").splitlines():
                    line = raw.strip()
                    if not line or line.startswith("#"):
                        continue
                    openmwcfg.write("content=" + line + "\n")
                    written.add(line.lower())
            else:
                loadOrder = {}
                for plugin in self.__organizer.pluginList().pluginNames():
                    loadIndex = self.__organizer.pluginList().loadOrder(plugin)
                    if loadIndex >= 0:
                        loadOrder[loadIndex] = plugin
                for pluginIndex in range(len(loadOrder)):
                    name = loadOrder[pluginIndex]
                    openmwcfg.write("content=" + name + "\n")
                    written.add(name.lower())
            for mod in self.__organizer.modList().allModsByProfilePriority():
                state = self.__organizer.modList().state(mod)
                if (state & mobase.ModState.ACTIVE) == 0:
                    continue
                modPath = Path(self.__organizer.modList().getMod(mod).absolutePath())
                for script in sorted(modPath.glob("*.omwscripts")):
                    key = script.name.lower()
                    if key in written:
                        continue
                    openmwcfg.write("content=" + script.name + "\n")
                    written.add(key)
'@
  $newContent = ($newContent -replace "`r`n", "`n").TrimEnd()
  $norm = $norm.Remove($idx, $oldContent.Length).Insert($idx, $newContent)
  Write-Host "Applied content-from-loadorder patch"
}

Set-PyNorm $norm
Write-Host "Patched $py"
Write-Host "Export target: $(Join-Path $p.OpenMWVR 'openmw.cfg')"
