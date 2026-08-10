# Mod Organizer 2 (portable) + local OpenMW cfg

## Install MO2 (portable, repo-local)

1. Download **Mod Organizer 2.5.2** from [GitHub releases](https://github.com/ModOrganizer2/modorganizer/releases)  
   Direct: https://github.com/ModOrganizer2/modorganizer/releases/download/v2.5.2/Mod.Organizer-2.5.2.7z  
   (Agent may download this into `local/downloads/` — no Nexus login.)
2. Extract to `local/MO2/` → `ModOrganizer.exe` present.
3. **Apply portable instance templates** (committed configs → live `local/`):

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/bootstrap-mo2-portable.ps1
   ```

   Optional: `-MorrowindPath "D:\Games\Morrowind"` or rely on `local/morrowind-path.txt` (agent resolves / asks).

4. **Important:** Any MO2 on the PC can see existing *global* AppData instances. A bare `ModOrganizer.exe` often reopens the old Morrowind instance (`CurrentInstance` in registry).
5. Launch with `local/bin/MO2.lnk`.

   This install is locked portable via `local/MO2/portable.txt` (ignores AppData global instances).

**Portable instance layout** (data mixed into the MO2 install folder):

```
local/MO2/
  ModOrganizer.exe
  ModOrganizer.ini          ← from bootstrap / template
  Launch MO2 (portable).bat
  mods/                     ← install mod archives here (names match modlist)
  profiles/Default/
    modlist.txt
    loadorder.txt
    plugins.txt
    archives.txt
    settings.ini
  overwrite/
  downloads/
```

Committed sources: `config-reference/mo2-portable/` + `scripts/bootstrap-mo2-portable.ps1`  
Canonical mod/load order also mirrored at `config-reference/MO2-modlist.txt` / `MO2-loadorder.txt`.

## OpenMW Export plugin (ModOrganizer-to-OpenMW)

Required Nexus download. `install-openmw-export-plugin.ps1` installs it into `local/MO2/plugins/` and patches export to `local/OpenMW-VR/openmw.cfg`.

Initial setup also writes that cfg via `write-openmw-local-cfg.ps1`. Use **Tools → Export to OpenMW** later when changing mods in the MO2 UI.

## Local cfg path

```
$REPO/local/OpenMW-VR/openmw.cfg
```

OpenMW loads **both**:

1. `local/OpenMW-VR/openmw.cfg` (local — always loaded)
2. `$OPENMW_USER/openmw.cfg` (user — via `config="?userconfig?"` in local file)

List options merge: all `data=` and `content=` lines from **both** files apply.

## After every mod change

1. Enable/disable mods in MO2 left pane (or update `config-reference/` + re-bootstrap).
2. Set plugin load order.
3. Re-run `write-openmw-local-cfg.ps1`.
4. Do **not** wipe Documents user cfg unless changing VR paths/scripts there.

## Installing a mod into MO2

1. Archive in `local/downloads/` (user confirms Nexus drops).
2. MO2 → Install Mod → install to `mods/` (folder name should match `modlist.txt` entries).
3. Enable mod; fix load order; re-run `write-openmw-local-cfg.ps1`.

**Note:** If `mods/` is empty, MO2 may rewrite `modlist.txt` down to DLC-only. Re-run bootstrap or restore from `config-reference/` after installing mods.

## OpenMW-specific mod types

- `.esp` / `.esm` — classic plugins (load order)
- `.omwscripts` — OpenMW Lua (e.g. Smart Ammo)
- Patches under `OpenMW/` or `Data Files/` subfolders — install as usual

## Launching VR with mods

1. Confirm `local/OpenMW-VR/openmw.cfg` exists (written by setup scripts).
2. Run `local/OpenMW-VR/Launch OpenMW-VR (VDXR).bat` (templates in `config-reference/openmw-vr/`).

## If mods stop appearing in VR

- Local cfg out of date after MO2 changes — re-run `write-openmw-local-cfg.ps1`.
- Launched a different OpenMW build whose local cfg has no mod `data=` lines.
- Mod paths in local cfg point to moved/deleted MO2 mod folders.

Config reference: `config-reference/` (see `config-reference/README.md`).
