# OpenMW-VR installation

## Prerequisites

- **Morrowind GOTY** (Steam) — path `$MORROWIND` (ask user if unknown)
- ESMs present: `Morrowind.esm`, `Tribunal.esm`, `Bloodmoon.esm`
- Akella as MO2 mod (see `01-akella.md`)
- VR: Virtual Desktop + Quest, or SteamVR headset

## Install OpenMW-VR

1. Download **OpenMW-VR 0.50.1** from [madsbuvi/openmw releases](https://github.com/madsbuvi/openmw/releases) (Windows installer or 7z).
2. Prefer dropping the archive in `local/downloads/`.
3. Extract/install to:

   `local/OpenMW-VR/`

   (absolute: `$REPO/local/OpenMW-VR`)

4. If an installer wants a system path, extract with 7-Zip into `local/OpenMW-VR/` instead.

## First-time config

1. Run `openmw-iniimporter.exe` from `local/OpenMW-VR/` (imports `Morrowind.ini`).
2. User config lands in `$OPENMW_USER` (typically `%USERPROFILE%\Documents\My Games\OpenMW\openmw.cfg`).
3. Fix paths in user `openmw.cfg` (use **absolute** paths resolved on this machine):

```ini
data="<absolute $MORROWIND>/Data Files"
data="<absolute $OPENMW_VR>/resources/vfs-mw"
resources=<absolute $OPENMW_VR>/resources
content=Morrowind.esm
content=Tribunal.esm
content=Bloodmoon.esm
```

4. VR/gameplay settings in `$OPENMW_USER/settings.cfg`.

   Key sections: `[Stereo] multiview`, `[VR] player height`, `[Terrain]`, `[Game] graphic herbalism`, `[Water]`.

## Launch scripts (in `local/OpenMW-VR/`)

| Script | Use when |
|--------|----------|
| `Launch OpenMW-VR (VDXR).bat` | **Virtual Desktop / Quest** — no SteamVR |
| `Launch OpenMW-VR.bat` | Wired SteamVR (Index/Vive) |
| `OpenMW-VR Launcher.bat` | Flat config/settings only |

See `04-virtual-desktop-vdxr.md` for VD setup.

## Desktop shortcuts

Point shortcuts at the bat files above or directly at `openmw_vr.exe` after VR runtime is ready.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `XR_ERROR_FORM_FACTOR_UNAVAILABLE` | Headset off or VR runtime not running |
| Game starts without mods | Wrong `openmw.cfg` — see `03-mod-organizer-2.md` |
| Log file | `$OPENMW_USER/openmw.log` |
