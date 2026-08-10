# Active mods and load order

Snapshot reference from a working MO2 instance (see `config-reference/`).  
Sources: `config-reference/MO2-modlist.txt`, `MO2-loadorder.txt`, `openmw.cfg.mo2-export`

On a new machine, recreate this under `local/MO2/` via setup scripts; `write-openmw-local-cfg.ps1` writes `local/OpenMW-VR/openmw.cfg`.

## MO2 mod list (left pane)

| Enabled | Mod folder |
|---------|------------|
| Yes | Akella |
| Yes | Smart Ammo for OpenMW-Lua |
| Yes | OpenMW Containers Animated |
| Yes | Patch for Purists |
| Yes | Project Atlas |
| Yes | Better Balanced Combat |
| Yes | Height Maps |
| Yes | NighttimeDoorLocks-LD |
| Yes | Expansion Delay |
| Yes | Normal Maps |
| Yes | Morrowind Optimization Patch |
| Yes | Near Vanilla Road Sign Replacer |
| Yes | Graphic Herbalism |

DLC markers in modlist: Tribunal, Bloodmoon (base Morrowind implied).

## Plugin load order (`loadorder.txt`)

1. Morrowind.esm  
2. Tribunal.esm  
3. Bloodmoon.esm  
4. Patch for Purists.esm  
5. Better Balanced Combat.esp  
6. chuzei_helm_no_neck.esp  
7. Lake Fjalding Anti-Suck.ESP  
8. NighttimeDoorLocks-LD 1.1b.esp  
9. Expansion Delay.ESP  
10. Containers Animated.esp  
11. NearVanillaRoadSigns.esp  

`smart-ammo.omwscripts` stays in the user `openmw.cfg` (`content=`), not necessarily in MO2 loadorder.  
Graphic Herbalism is meshes-only (no `.esp`); needs OpenMW `graphic herbalism = true` (in `settings.cfg`).

## Not installed in MO2 (from original guide)

- Unofficial Morrowind Official Plugins Patch (UMOPP)
- Abot Silt Striders / Boats / Gondoliers
- Dynamic Timescale
- Ultimate Icon Replacer

## Downloads

User typically leaves Nexus archives in `%USERPROFILE%\Downloads`; scripts stage them into `local/downloads/`. Typical set for this list:

- Patch for Purists, UMOPP, MOP, Project Atlas, Height/Normal Maps
- Expansion Delay, Graphic Herbalism, Containers Animated, BBC
- Nighttime Door Locks, Smart Ammo, Dynamic Timescale
- ModOrganizer-to-OpenMW 4.2.0 plugin
- Optional: UMOPP, Dynamic Timescale
- **Required with Nexus downloads:** `TES3Morrowind_s.zip` → MO2 mod **Akella** (`docs/00-download-links.md` / `01-akella.md`)

## Visual mods note

**Height Maps** and **Normal Maps** (Project Atlas companions) change visuals. Disable in MO2 if you want strictly vanilla look in VR.

## After local cfg write

Expected `content=` lines in the **local** `openmw.cfg` (plus any `.omwscripts` kept in user cfg) should match the load order above.
