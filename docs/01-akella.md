# Akella

Install Akella as a normal **MO2 asset mod**.

## Source

- Archive: `TES3Morrowind_s.zip` (~194 MB)
- Preferred drop zone: `%USERPROFILE%\Downloads` → staged to `local/downloads/TES3Morrowind_s.zip`

## Layout

Archive:

```
Data Files/Sound/Vo/...
Data Files/Video/   ← skip
```

MO2 mod root:

```
local/MO2/mods/Akella/Sound/Vo/...
```

OpenMW loads it via MO2 Export `data=` like any other mod.

## Install

```powershell
powershell -ExecutionPolicy Bypass -File scripts/install-akella.ps1
```

`-Force` reinstalls the mod folder from the zip. Script enables **Akella** in the modlist; then **Export to OpenMW**.

## Verify

- Sample: `local/MO2/mods/Akella/Sound/Vo/a/f/Hlo_AF000a.mp3`
