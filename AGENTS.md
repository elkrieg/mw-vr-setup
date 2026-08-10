# OpenMW-VR setup — agent workflow

When working in this repo on Morrowind / OpenMW-VR / MO2 tasks, **follow this workflow exactly**.

Paths under `local/` are preferred for anything we install. Absolute machine paths belong only to external apps (Steam game, OpenMW user config, VR streamer). See `paths.md`.

## Workflow (mandatory order)

### 1. Greeting → user downloads (Nexus + Akella) → stop

On a fresh setup session:

1. Greet briefly.
2. Ensure `TASKS.md` exists (create from `docs/` + `config-reference/` if missing; include URLs from `docs/00-download-links.md`).
3. **First real action after the greeting:** paste the full **§User downloads** block from `TASKS.md` / `docs/00-download-links.md` into the chat — Nexus table **and** Akella (`TES3Morrowind_s.zip`). Never web-search for these URLs; edit that doc when a link changes.
4. Tell the user they can leave archives in their usual **Downloads** folder (`%USERPROFILE%\Downloads`) — that is the expected default. `local/downloads/` also works if they prefer.
5. **Hard stop.** Do not download, stage, install, or run any setup scripts in this turn. Wait until the user says they finished downloading.

### 2. After user confirms downloads

Only then continue:

1. Stage archives from the user’s Downloads (default) via `scripts/stage-downloads.ps1` / `complete-local-setup.ps1` (`-StageFrom` defaults to `~/Downloads`).
2. Run the rest of install/configure with scripts only (below).
3. Update `TASKS.md` after each meaningful step.

**Do not** run wide filesystem searches. Use `paths.md` / `local/README.md` and ask the user for anything unknown.

### 3. Install / configure — use scripts only

**Do not re-derive install logic in chat.** See `scripts/README.md`.

```powershell
powershell -ExecutionPolicy Bypass -File scripts/complete-local-setup.ps1
```

That chain:

1. Download public engines  
2. Stage user archives (Nexus + Akella) from Downloads by default  
3. Install OpenMW-VR + MO2  
4. Bootstrap portable MO2 (`portable.txt` lock)  
5. Install + patch OpenMW export → always `local/OpenMW-VR/openmw.cfg`  
6. Sync mods / Smart Ammo  
7. Install Akella as MO2 mod (`local/MO2/mods/Akella`)  
8. Write local + user OpenMW configs  
9. Create `local/bin/MO2.lnk` + `OpenMW-Launcher.lnk`

Then user: MO2 → **Export to OpenMW** once (confirm path is local).

## Key paths

| What | Path |
|------|------|
| Launchers | `local/bin/MO2.lnk`, `local/bin/OpenMW-Launcher.lnk` |
| OpenMW-VR | `local/OpenMW-VR/` |
| Local cfg (MO2 export) | `local/OpenMW-VR/openmw.cfg` |
| MO2 portable | `local/MO2/` (`portable.txt`, `mods/`, `profiles/`) |
| Config reference | `config-reference/` |
| Scripts | `scripts/` |
| User Downloads (Nexus default) | `%USERPROFILE%\Downloads` → staged into `local/downloads/` |
| User cfg | `%USERPROFILE%\Documents\My Games\OpenMW\` |
| Steam Morrowind | ask / typical Steam `steamapps/common/Morrowind` |

## Config model

| File | Role |
|------|------|
| `local/OpenMW-VR/openmw.cfg` | MO2 export (`data=` / `content=`) |
| User `openmw.cfg` | Fallbacks, `vfs-mw`, `resources=`, `.omwscripts` |

Masters order: Morrowind → Tribunal → Bloodmoon (else OpenMW shows `!` on Bloodmoon).

## Doc index

- `docs/00-download-links.md` (canonical Nexus/public URLs)
- `docs/01` … `docs/05`
- `config-reference/README.md`
- `scripts/README.md`
- `local/README.md`
