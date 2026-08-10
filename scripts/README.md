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
| `complete-local-setup.ps1` | Full build into `local/` (stage first; engine download only if missing) |
| `download-public-engines.ps1` | Backup: fetch OpenMW-VR / MO2 only if still missing after stage |
| `stage-downloads.ps1` | Copy archives from user Downloads into `local/downloads/` |
| `install-openmw-vr.ps1` | Extract OpenMW-VR |
| `install-mo2.ps1` | Extract MO2 |
| `bootstrap-mo2-portable.ps1` | Portable instance + `portable.txt` lock |
| `install-openmw-export-plugin.ps1` | Install ModOrganizer-to-OpenMW into MO2 plugins |
| `patch-openmw-export-local.ps1` | Force export → `local/OpenMW-VR/openmw.cfg` |
| `sync-mods-from-instance.ps1` | Copy mods from another MO2 `mods/` (Akella / Graphic Herbalism / Smart Ammo use dedicated installers after) |
| `install-akella.ps1` | Install Akella as MO2 mod |
| `install-graphic-herbalism.ps1` | Install Graphic Herbalism (`00 Core + Vanilla Meshes`) from staged archive |
| `install-smart-ammo.ps1` | Install Smart Ammo from staged Nexus zip + write MO2 `meta.ini` |
| `install-npc-schedule.ps1` | Install NPC Schedule from staged rar (strip `Data Files\`) |
| `install-project-atlas.ps1` | Install Project Atlas BAIN packages (skips Glow in the Dahrk by default) |
| `install-mop.ps1` | Install Morrowind Optimization Patch (**00 Core** only by default) |
| `install-vr-gameplay-mods.ps1` | Install Impact Effects, Lua Physics, Better VR Grabbing |
| `write-openmw-local-cfg.ps1` | Write local `openmw.cfg` |
| `apply-openmw-user-config.ps1` | Apply user cfg + settings |
| `install-local-bin.ps1` | `MO2.lnk` + `OpenMW-Launcher.lnk` |

Templates: `config-reference/`.
