# Download links (canonical)

Copy this block into `TASKS.md` when creating/refreshing the task list.

Agents (see `AGENTS.md` §1):

1. Greet, then paste **§User downloads** (Nexus table **and** Akella) into chat — **and stop**.
2. Resume only after the user says downloads are done.
3. Expect files in the user’s **Downloads** folder; `stage-downloads.ps1` / `complete-local-setup.ps1` stage from there into `local/downloads/`.

Do not web-search for these URLs.

Drop zone (user): `%USERPROFILE%\Downloads` (default). Optional: `local/downloads/`.

## User downloads — show first, then wait

### Nexus login

| Mod | URL |
|-----|-----|
| ModOrganizer-to-OpenMW | https://www.nexusmods.com/morrowind/mods/45642 |
| Patch for Purists | https://www.nexusmods.com/morrowind/mods/45096 |
| Morrowind Optimization Patch | https://www.nexusmods.com/morrowind/mods/45384 |
| Project Atlas | https://www.nexusmods.com/morrowind/mods/45399 |
| Better Balanced Combat | https://www.nexusmods.com/morrowind/mods/46596 |
| OpenMW Containers Animated | https://www.nexusmods.com/morrowind/mods/46232 |
| Expansion Delay | https://www.nexusmods.com/morrowind/mods/47588 |
| Nighttime Door Locks (LD) | https://www.nexusmods.com/morrowind/mods/45526 |
| Near Vanilla Road Sign Replacer | https://www.nexusmods.com/morrowind/mods/44957 |
| Normal maps (Atlas companion) | https://www.nexusmods.com/morrowind/mods/50586 |
| Smart Ammo for OpenMW-Lua | https://www.nexusmods.com/morrowind/mods/51274 |
| Graphic Herbalism (OpenMW) | https://www.nexusmods.com/morrowind/mods/46599 |

Notes:

- Nighttime Door Locks: prefer **NighttimeDoorLocks-LD Purists Version** if listed under Optional.
- Height Maps: optional/height-map files from Atlas / Normal Maps pages; skip for vanilla look.
- Graphic Herbalism: use **00 Core + Vanilla Meshes** from the archive (OpenMW; `graphic herbalism = true` in settings).
- Optional extras (no fixed URL here): UMOPP, Dynamic Timescale.

### Akella (required with Nexus)

| What | URL / archive |
|------|---------------|
| Akella (звук, оригинал) | https://www.zoneofgames.ru/games/elder_scrolls_3_morrowind_the/files/6589.html → `TES3Morrowind_s.zip` (~194 MB) |

Game page (список переводов): https://www.zoneofgames.ru/games/elder_scrolls_3_morrowind_the/

Drop `TES3Morrowind_s.zip` in the same Downloads folder as the Nexus archives. Installed as MO2 mod **Akella** by `scripts/install-akella.ps1` during `complete-local-setup.ps1` (see `01-akella.md`).

## Public (agent only after user confirms downloads)

Handled by `scripts/download-public-engines.ps1` (via `complete-local-setup.ps1`):

| What | URL |
|------|-----|
| OpenMW-VR 0.50.1 | https://github.com/madsbuvi/openmw/releases/download/openmw-vr-0.50.1-rc2/OpenMW-VR-0.50.1-win64.exe |
| MO2 2.5.2 | https://github.com/ModOrganizer2/modorganizer/releases/download/v2.5.2/Mod.Organizer-2.5.2.7z |
