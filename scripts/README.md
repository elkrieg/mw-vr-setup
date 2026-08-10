# Setup scripts

```powershell
powershell -ExecutionPolicy Bypass -File scripts\<name>.ps1
```

Main entry (after agent resolved Morrowind → `local/morrowind-path.txt` or `-MorrowindPath`):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/complete-local-setup.ps1 -MorrowindPath "D:\Games\Morrowind"
```

Or with cache file already written:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/complete-local-setup.ps1
```

| Script | Purpose |
|--------|---------|
| `_common.ps1` | Shared helpers; resolves Morrowind from `-MorrowindPath` or `local/morrowind-path.txt` |
| `complete-local-setup.ps1` | Full build into `local/` (after Nexus + Akella downloads + Morrowind path) |
| `download-public-engines.ps1` | Fetch OpenMW-VR, MO2 if missing from Downloads |
| `stage-downloads.ps1` | Copy archives from user Downloads into `local/downloads/` |
| `install-openmw-vr.ps1` | Extract OpenMW-VR |
| `install-mo2.ps1` | Extract MO2 |
| `bootstrap-mo2-portable.ps1` | Portable instance + `portable.txt` lock |
| `install-openmw-export-plugin.ps1` | Install ModOrganizer-to-OpenMW into MO2 plugins |
| `patch-openmw-export-local.ps1` | Force export → `local/OpenMW-VR/openmw.cfg` |
| `sync-mods-from-instance.ps1` | Copy mods from another MO2 `mods/` (incl. Smart Ammo) |
| `install-akella.ps1` | Install Akella as MO2 mod |
| `write-openmw-local-cfg.ps1` | Write local `openmw.cfg` |
| `apply-openmw-user-config.ps1` | Apply user cfg + settings |
| `install-local-bin.ps1` | `MO2.lnk` + `OpenMW-Launcher.lnk` |

Templates: `config-reference/`.
