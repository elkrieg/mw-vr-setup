# OpenMW-VR setup — agent workflow

When working in this repo on Morrowind / OpenMW-VR / MO2 tasks, **follow this workflow exactly**.

Paths under `local/` are preferred for anything we install. Absolute machine paths belong only to external apps (Steam game, OpenMW user config, VR streamer). See `paths.md`.

## Workflow (mandatory order)

### 1. Greeting → user downloads (engines + Nexus + Akella) → stop

On a fresh setup session:

1. Greet briefly.
2. Ensure `TASKS.md` exists (create from `docs/` + `config-reference/` if missing; include URLs from `docs/00-download-links.md`).
3. **First real action after the greeting:** paste the full **§User downloads** block from `TASKS.md` / `docs/00-download-links.md` into the chat — **engines** (OpenMW-VR + MO2), Nexus table, **and** Akella (`TES3Morrowind_s.zip`). Never web-search for these URLs; edit that doc when a link changes.
4. Tell the user they can leave archives in their usual **Downloads** folder (`%USERPROFILE%\Downloads`) — that is the expected default. `local/downloads/` also works if they prefer.
5. **Hard stop.** Do not download, stage, install, or run any setup scripts in this turn. Wait until the user says they finished downloading.

### 2. After user confirms downloads

Only then continue:

1. **Resolve Morrowind install path (agent, not a dedicated search script).**
   - Check `local/morrowind-path.txt` if present.
   - Otherwise use normal clues: Steam `libraryfolders.vdf` → `steamapps/common/Morrowind` with `Data Files/Morrowind.esm`, existing OpenMW/MO2 configs that already point at a game path.
   - **Do not** crawl the whole disk.
   - If found: may briefly confirm with the user; then save one line to `local/morrowind-path.txt` and pass `-MorrowindPath` into setup scripts.
   - If not found: **ask the user** for the path; save it the same way.
2. Run install via `scripts/complete-local-setup.ps1` (stages from Downloads first; engine self-download is backup only if still missing).
3. Update `TASKS.md` after each meaningful step.

### 3. Install / configure — use scripts only

**Do not re-derive install logic in chat.** See `scripts/README.md`.

```powershell
powershell -ExecutionPolicy Bypass -File scripts/complete-local-setup.ps1 -MorrowindPath "<resolved path>"
```

(Or rely on `local/morrowind-path.txt` after the agent wrote it.)

That chain:

1. Stage user archives (engines + Nexus + Akella) from Downloads by default
2. Resolve public engines — **fallback download only if still missing** after stage
3. Install OpenMW-VR + MO2
4. Bootstrap portable MO2 (`portable.txt` lock)
5. Install + patch ModOrganizer-to-OpenMW (MO2 plugin)
6. Sync mods from existing MO2 instance (bulk copy; Lua/special mods may still need archive installers)
7. Install Akella as MO2 mod (`local/MO2/mods/Akella`)
8. Install Graphic Herbalism from staged archive if missing after sync
9. Install Smart Ammo from staged Nexus zip (`install-smart-ammo.ps1`, proper `meta.ini`)
10. Install NPC Schedule from staged archive (`install-npc-schedule.ps1`)
11. Install Project Atlas from BAIN packages (`install-project-atlas.ps1`; no Glow in the Dahrk patch)
12. Install Morrowind Optimization Patch core only (`install-mop.ps1`)
13. Install VR gameplay Lua mods (`install-vr-gameplay-mods.ps1`)
14. Write local `openmw.cfg` via `write-openmw-local-cfg.ps1` + user OpenMW configs
15. Create `local/bin/MO2.lnk` + `OpenMW-Launcher.lnk`

Local cfg is written by scripts; ModOrganizer-to-OpenMW stays installed for MO2 Export when needed.

## Key paths

| What | Path |
|------|------|
| Launchers | `local/bin/MO2.lnk`, `local/bin/OpenMW-Launcher.lnk` |
| OpenMW-VR | `local/OpenMW-VR/` |
| Local cfg (script-written) | `local/OpenMW-VR/openmw.cfg` |
| MO2 portable | `local/MO2/` (`portable.txt`, `mods/`, `profiles/`) |
| Morrowind path cache | `local/morrowind-path.txt` (one absolute path; agent-written) |
| Config reference | `config-reference/` |
| Scripts | `scripts/` |
| User Downloads (primary drop zone) | `%USERPROFILE%\Downloads` → staged into `local/downloads/` |
| User cfg | `%USERPROFILE%\Documents\My Games\OpenMW\` |
| Steam Morrowind | resolved per machine → cache / `-MorrowindPath` |

## Config model

| File | Role |
|------|------|
| `local/OpenMW-VR/openmw.cfg` | Mod `data=` / `content=` (incl. `.omwscripts`) from `write-openmw-local-cfg.ps1` |
| User `openmw.cfg` | Fallbacks, `vfs-mw`, `resources=` |

Masters order: Morrowind → Tribunal → Bloodmoon (else OpenMW shows `!` on Bloodmoon).

## Doc index

- `docs/00-download-links.md` (canonical Nexus/public URLs)
- `docs/01` … `docs/05`
- `config-reference/README.md`
- `scripts/README.md`
- `local/README.md`
