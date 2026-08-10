# Active mods and load order

Snapshot reference from a working MO2 instance (see `config-reference/`).  
Sources: `config-reference/MO2-modlist.txt`, `MO2-loadorder.txt`, `openmw.cfg.mo2-export`

On a new machine, recreate this under `local/MO2/` via setup scripts; `write-openmw-local-cfg.ps1` writes `local/OpenMW-VR/openmw.cfg`.

## MO2 mod list (left pane)

Highest priority at the top (OpenMW `data=` is written bottom→top so later paths win).

| Enabled | Mod folder |
|---------|------------|
| Yes | Better VR Grabbing Update |
| Yes | Lua Physics |
| Yes | OpenMW Impact Effects |
| Yes | Graphic Herbalism |
| Yes | Morrowind Optimization Patch |
| Yes | Normal Maps |
| Yes | Height Maps |
| Yes | Project Atlas |
| Yes | Near Vanilla Road Sign Replacer |
| Yes | Smart Ammo for OpenMW-Lua |
| Yes | OpenMW Containers Animated |
| Yes | Patch for Purists |
| Yes | Better Balanced Combat |
| Yes | NighttimeDoorLocks-LD |
| Yes | Expansion Delay |
| Yes | NPC Schedule |
| Yes | Akella |

DLC markers in modlist: Tribunal, Bloodmoon (base Morrowind implied).

## Plugin load order (`loadorder.txt`)

1. Morrowind.esm  
2. Tribunal.esm  
3. Bloodmoon.esm  
4. Patch for Purists.esm  
5. Better Balanced Combat.esp  
6. NPC_Schedule(beta).esp  
7. NighttimeDoorLocks-LD 1.1b.esp  
8. Expansion Delay.ESP  
9. Containers Animated.esp  
10. NearVanillaRoadSigns.esp  

Lua packs (written by `write-openmw-local-cfg.ps1` from enabled mod folders): `smart-ammo.omwscripts`, `Impact Effects.omwscripts`, `LuaPhysicsEngine.omwscripts`, `BVR_grabbing.omwscripts`.  
Graphic Herbalism is meshes-only (no `.esp`); needs OpenMW `graphic herbalism = true` (in `settings.cfg`).  
MOP optional ESPs (`chuzei_helm_no_neck.esp`, `Lake Fjalding Anti-Suck.ESP`) are **not** used with core-only MOP.

## Not installed in MO2 (from original guide)

- Unofficial Morrowind Official Plugins Patch (UMOPP)
- Abot Silt Striders / Boats / Gondoliers
- Dynamic Timescale
- Ultimate Icon Replacer

## Downloads

User typically leaves Nexus archives in `%USERPROFILE%\Downloads`; scripts stage them into `local/downloads/`. Typical set for this list:

- Patch for Purists, UMOPP, MOP, Project Atlas, Height/Normal Maps
- Expansion Delay, Graphic Herbalism, Containers Animated, BBC
- Nighttime Door Locks, Smart Ammo, NPC Schedule, Dynamic Timescale
- ModOrganizer-to-OpenMW 4.2.0 plugin
- Optional: UMOPP, Dynamic Timescale
- **Required with Nexus downloads:** `TES3Morrowind_s.zip` → MO2 mod **Akella** (`docs/00-download-links.md` / `01-akella.md`)

## Export vs script cfg

Prefer `scripts/write-openmw-local-cfg.ps1` after mod changes. MO2 **Export to OpenMW** is patched to read `loadorder.txt` + `*.omwscripts`; an empty MO2 `plugins.txt` previously dropped most `content=` lines (Smart Ammo + unchecked launcher plugins).

## Visual mods note

**Height Maps** and **Normal Maps** (Project Atlas companions) change visuals. Disable in MO2 if you want strictly vanilla look in VR.

**Project Atlas packages:** install via `install-project-atlas.ps1`. Default skips **06 Glow in the Dahrk Patch**. This setup does not use Glow in the Dahrk at all — do not download it. Keep **07 Graphic Herbalism Patch** when using Graphic Herbalism.

**Morrowind Optimization Patch:** `install-mop.ps1` installs **00 Core** only. Optional BAIN packages (Lake Fjalding, Chuzei Fix, Weapon Sheathing, Better Vanilla Textures, GH patch) stay off unless you pass the matching `-Include*` switches.

## After local cfg write

Expected `content=` lines in the **local** `openmw.cfg` (plus any `.omwscripts` kept in user cfg) should match the load order above.
