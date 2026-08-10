# Setup scripts

```powershell
powershell -ExecutionPolicy Bypass -File scripts\<name>.ps1
```

Main entry:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/complete-local-setup.ps1
```

| Script | Purpose |
|--------|---------|
| `_common.ps1` | Shared helpers |
| `complete-local-setup.ps1` | Full build into `local/` (run only after user confirms Nexus + Akella downloads) |
| `download-public-engines.ps1` | Fetch OpenMW-VR, MO2 (engines only; mods from Nexus) |
| `stage-downloads.ps1` | Copy archives from user Downloads (default) into `local/downloads/` |
| `install-openmw-vr.ps1` | Extract OpenMW-VR |
| `install-mo2.ps1` | Extract MO2 |
| `bootstrap-mo2-portable.ps1` | Portable instance + `portable.txt` lock |
| `install-openmw-export-plugin.ps1` | Install export plugin |
| `patch-openmw-export-local.ps1` | Force export → `local/OpenMW-VR/openmw.cfg` |
| `sync-mods-from-instance.ps1` | Copy mods from another MO2 `mods/` |
| `install-smart-ammo-mod.ps1` | Install Smart Ammo from zip |
| `install-akella.ps1` | Install Akella `TES3Morrowind_s.zip` as MO2 mod `Akella` |
| `write-openmw-local-cfg.ps1` | Write local `openmw.cfg` |
| `apply-openmw-user-config.ps1` | Apply user cfg + settings |
| `install-local-bin.ps1` | `MO2.lnk` + `OpenMW-Launcher.lnk` |

Templates: `config-reference/`.
