# Paths — OpenMW / MO2 / VR

Prefer **repo-local** paths under `local/`. Do not full-disk search; ask the user for external locations if unknown.

All `local/...` paths are relative to this repository root.

## Repo-local (preferred)

| Path | Purpose |
|------|---------|
| `local/bin/MO2.lnk` | Shortcut to Mod Organizer (exe icon) |
| `local/bin/OpenMW-Launcher.lnk` | Shortcut to OpenMW launcher (exe icon) |
| `local/downloads/` | Staged archives (from user Downloads or direct drop) |
| `local/staging/` | Temporary extract folders |
| `local/OpenMW-VR/` | OpenMW-VR install, `openmw_vr.exe` |

| `local/OpenMW-VR/openmw.cfg` | **Local config** — MO2 export target (mod list) |
| `local/MO2/` | Portable Mod Organizer 2 (+ portable instance data) |
| `local/MO2/plugins/` | OpenMW Export plugin (`OpenMWExport.py`) |
| `local/MO2/mods/` | Installed mod folders (portable instance) |
| `local/MO2/profiles/Default/` | `modlist.txt`, `loadorder.txt`, `plugins.txt` |
| `local/MO2/ModOrganizer.ini` | Portable instance marker/settings |
| `config-reference/` | Known-good configs + portable templates (see `config-reference/README.md`) |
| `config-reference/mo2-portable/` | MO2 portable templates applied by bootstrap script |
| `config-reference/openmw-vr/` | OpenMW-VR launch bat templates |
| `scripts/` | Reusable install/config scripts (`scripts/README.md`) |
| `scripts/complete-local-setup.ps1` | Full local rehearsal orchestration |

Ensure folders exist before install (see `local/README.md`).

## External (ask user; machine-specific)

| What | Typical location | Notes |
|------|------------------|-------|
| User Downloads (Nexus) | `%USERPROFILE%\Downloads` | Default place user drops Nexus archives; staged by `stage-downloads.ps1` |
| Steam Morrowind GOTY | Steam `steamapps/common/Morrowind` | Base ESMs / BSA / `Data Files` |
| OpenMW user `openmw.cfg` | `%USERPROFILE%\Documents\My Games\OpenMW\openmw.cfg` | Fallbacks, vfs-mw, resources, scripts |
| OpenMW `settings.cfg` | same folder | VR, terrain, water, saves |
| OpenMW log | same folder `openmw.log` | Troubleshooting |
| Virtual Desktop Streamer | system Program Files | Quest wireless; set OpenXR → VDXR |
| 7-Zip | system install or PATH | Extract `.7z` / `.rar` |

## Path placeholders in docs

When writing configs or commands, use these tokens and resolve them on the current machine:

| Token | Resolves to |
|-------|-------------|
| `$REPO` | Absolute path to this repository root |
| `$OPENMW_VR` | `$REPO/local/OpenMW-VR` |
| `$MO2` | `$REPO/local/MO2` |
| `$MO2_INSTANCE` | `$REPO/local/MO2-instance` |
| `$MORROWIND` | User’s Steam Morrowind folder |
| `$OPENMW_USER` | User’s `Documents/My Games/OpenMW` folder |

Example PowerShell:

```powershell
$REPO = (Resolve-Path ".").Path   # from repo root
$OPENMW_VR = Join-Path $REPO "local\OpenMW-VR"
$MORROWIND = "<ask user>"
```
