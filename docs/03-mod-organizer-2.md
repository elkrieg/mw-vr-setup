# Mod Organizer 2 + OpenMW export

## Install MO2 (portable, repo-local)

1. Download **Mod Organizer 2.5.2** from [GitHub releases](https://github.com/ModOrganizer2/modorganizer/releases)  
   Direct: https://github.com/ModOrganizer2/modorganizer/releases/download/v2.5.2/Mod.Organizer-2.5.2.7z  
   (Agent may download this into `local/downloads/` — no Nexus login.)
2. Extract to `local/MO2/` → `ModOrganizer.exe` present.
3. **Apply portable instance templates** (committed configs → live `local/`):

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/bootstrap-mo2-portable.ps1
   ```

   Optional: `-MorrowindPath "D:\Games\Morrowind"` if Steam path differs.

4. **Important:** Any MO2 on the PC can see existing *global* AppData instances. A bare `ModOrganizer.exe` often reopens the old Morrowind instance (`CurrentInstance` in registry).
5. Launch with `local/bin/MO2.lnk`.

   This install is locked portable via `local/MO2/portable.txt` (ignores AppData global instances).
   Export is patched to always write `local/OpenMW-VR/openmw.cfg` (not `Games\OpenMW-VR`).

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

## OpenMW Export plugin

1. Download [ModOrganizer-to-OpenMW 4.2.0](https://www.nexusmods.com/morrowind/mods/45642) (Nexus #45642) into `local/downloads/`.
2. Copy into MO2 plugins folder:

   - `OpenMWExport.py`
   - `openmw.ico`

   Path: `local/MO2/plugins/`

3. Restart MO2 → **Tools** (wrench) → **Export to OpenMW**.

Bootstrap already sets exporter path to:

```
$REPO/local/OpenMW-VR/openmw.cfg
```

## Export path (correct for this layout)

MO2 OpenMW Exporter → **local** config next to `openmw_vr.exe`:

```
$REPO/local/OpenMW-VR/openmw.cfg
```

OpenMW loads **both**:

1. `local/OpenMW-VR/openmw.cfg` (local — always loaded)
2. `$OPENMW_USER/openmw.cfg` (user — via `config="?userconfig?"` in local file)

List options merge: all `data=` and `content=` lines from **both** files apply.

## After every mod change

1. Enable/disable mods in MO2 left pane.
2. Set plugin load order.
3. **Tools → Export to OpenMW** (writes local cfg only).
4. Do **not** wipe Documents user cfg unless changing VR paths/scripts there.

## Installing a mod into MO2

1. Archive in `local/downloads/` (user confirms Nexus drops).
2. MO2 → Install Mod → install to `mods/` (folder name should match `modlist.txt` entries).
3. Enable mod; fix load order; Export to OpenMW.

**Note:** If `mods/` is empty, MO2 may rewrite `modlist.txt` down to DLC-only. Re-run bootstrap or restore from `config-reference/` after installing mods.

## OpenMW-specific mod types

- `.esp` / `.esm` — classic plugins (load order)
- `.omwscripts` — OpenMW Lua (e.g. Smart Ammo)
- Patches under `OpenMW/` or `Data Files/` subfolders — install as usual

## Launching VR with mods

1. Export to OpenMW (`local/OpenMW-VR/openmw.cfg`).
2. Run `local/OpenMW-VR/Launch OpenMW-VR (VDXR).bat` (templates in `config-reference/openmw-vr/`).

## If mods stop appearing in VR

- Forgot to **Export to OpenMW** after changing MO2 load order.
- Launched a different OpenMW build whose local cfg has no export.
- Mod paths in local cfg point to moved/deleted MO2 mod folders.

Config reference: `config-reference/` (see `config-reference/README.md`).
