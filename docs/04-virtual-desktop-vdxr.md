# Virtual Desktop (VDXR) — no SteamVR

For Quest + Virtual Desktop wireless PCVR.

## Streamer settings (PC)

1. Open **Virtual Desktop Streamer** (system install; ask user if path unknown).
2. **Options → OpenXR Runtime → VDXR** (not Automatic, not SteamVR).
3. Connect Quest via Virtual Desktop app first.
4. **Do not** start SteamVR.

Streamer settings are usually under ProgramData (`StreamerSettings.json`). Prefer setting OpenXR via the UI to **VDXR**.

## Launch OpenMW-VR

From the repo:

```
local/OpenMW-VR/Launch OpenMW-VR (VDXR).bat
```

Absolute: `$OPENMW_VR/Launch OpenMW-VR (VDXR).bat`

## Verify

VD performance overlay → **Runtime = VDXR**

## Tradeoffs

- ~10% better performance vs SteamVR path
- No SteamVR dashboard/overlays in-game — use VD menu for desktop

## OpenMW-VR compatibility

[Morrowind VR (OpenMW)](https://github.com/mbucchia/VirtualDesktop-OpenXR/wiki/Application-Compatibility) listed as VDXR-compatible.

## Controller note

If Meta Menu / menu button conflicts with VD shortcuts, rebind in-game: **Settings → Scripts → OpenMW VR Input settings**.
