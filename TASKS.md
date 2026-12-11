# Project Tasks — Village Life: Open World

## Status Legend
- `[x]` Complete
- `[~]` In Progress / Prototype Complete (pending asset downloads)
- `[ ]` Pending

---

## Pre-Production & Research (Hermes Agent)
- [x] `HANDOFF.md` received and merged from `origin/hermes-research` (`HANDOFF.md`)
- [x] `research/GAME_DESIGN_DOCUMENT.md` received (`research/GAME_DESIGN_DOCUMENT.md`)
- [x] `research/RESEARCH_REPORT.md` received (`research/RESEARCH_REPORT.md`)
- [x] `research/ASSET_INVENTORY.md` received (`research/ASSET_INVENTORY.md`)
- [x] `research/TECHNICAL_PLAN.md` received (`research/TECHNICAL_PLAN.md`)
- [x] `research/NPC_DESIGN.md` & `research/VOICE_ASSETS.md` received
- [x] Git branch workflow active (`antigravity-dev` synced with `origin/hermes-research`, `main` untouched)
- [ ] Download & import external CC0 3D/audio packs listed in `research/ASSET_INVENTORY.md` (not yet on disk; asset directories created under `assets/`)

## Resolved Design Decisions (Previously Blocked)
- [x] **Stamina System:** Simple stamina system — running drains stamina, resting (idle/walking) restores it.
- [x] **Day/Night Cycle:** 24-minute full in-game cycle (`1` real second = `1` in-game minute).
- [x] **Combat Scope:** Peaceful exploration game for v1.0 (`combat_enabled = false`, no combat systems).

---

## Phase 1: Project, Player & Camera (COMPLETE)
- [x] Initialize Godot 4.6.2 project with GL Compatibility renderer (`gl_compatibility` desktop + mobile)
- [x] Initialize Git repository and `.gitignore`
- [x] Create modular folder structure per `research/TECHNICAL_PLAN.md` §3.3 (`assets/`, `scenes/`, `scripts/`, `tests/`, `research/`)
- [x] Align `project.godot` performance budgets (`1024` directional shadow size, `60 Hz` physics, occlusion culling, MSAA off, ETC2/ASTC)
- [x] Map core input actions (`move_*`, `run`, `interact`, `pause`, `inventory`, `map`, `camera_zoom_in`, `camera_zoom_out`)
- [x] Implement `GameState` autoload (state, stamina events, peaceful mode flag, JSON save/load `user://save_slot_1.json`)
- [x] Implement `TimeManager` autoload (24-minute full cycle, minute/hour/day signals, save/load)
- [x] Build modular placeholder male character rig with `idle`, `walk`, and `run` animations
- [x] Implement `PlayerController` (smooth directional movement, rotation, collision, stamina drain/recovery, surface `RayCast3D`, interaction detection)
- [x] Implement `TopDownCamera` (angled 3D top-down, smooth follow, look-ahead, zoom, region `AABB` bounds clamping)
- [x] Verify Phase 1 via headless smoke tests (41/41 passing) and live Compatibility Renderer boot

## Phase 2: Playable Village Environment (COMPLETE — Placeholder Assets; CC0 Asset Swap Pending)
- [x] Create modular village prop scenes (`village_house`, `village_cottage`, `village_shop`, `town_hall`, `market_stall`, `village_tree`, `village_pine`, `lantern_post`, `village_bench`, `wooden_cart`)
- [x] Build expanded playable `village.tscn`: 10 houses, 4 interactive shops, `TownHall`, 5-stall market plaza, dirt/cobble roads & footpaths, 24 trees, roofed `VillageWell`, `NoticeBoard`, `CrossroadsSign`, `TravelWaystone`
- [x] Add `MultiMeshInstance3D` foliage scatter (`scripts/world/village_foliage.gd`) for grass, shrubs, wildflowers, and pebbles in 4 draw calls
- [x] Place 12 named NPC placeholder `Marker3D` positions under `NPCSpawns` matching `research/NPC_DESIGN.md`
- [x] Configure Compatibility Renderer lighting & atmosphere (`DayNightCycle` + emissive `LanternPost` streetlights + `1024` shadow map)
- [x] Build HUD (location badge, inspected count, in-game clock, stamina bar, controls hint, context prompt, toast) and `PauseMenu` (Resume, Save, Load, Reset, Quit)
- [x] Verify Phase 2 village environment via smoke tests (49/49 passing) and live Compatibility Renderer boot on Intel HD Graphics 4600
- [~] Replace placeholder meshes/animations with Hermes CC0 packs (`Quaternius Universal Base Characters`, `UAL`, `Medieval Village MegaKit`) once downloaded into `assets/`
- [ ] Bake `NavigationMesh` and `LightmapGI` for Village Center after final 3D models are imported

## Phase 3: NPCs, Dialogue, Voice & Quests (COMPLETE — Placeholder Models; CC0 Model Swap Pending)
- [x] Create realistic-proportioned customizable human NPC rig (`scenes/npc/npc_base.tscn`, `scenes/npc/npc_visual_placeholder.tscn`) with `idle`/`walk` animations and `visibility_range_end` optimization
- [x] Implement `NPCController` (`scripts/npc/npc_controller.gd`) with `E`-key interaction, waypoint patrol, and `TimeManager` daily schedule anchors
- [x] Connect all 12 existing `NPCSpawns` markers (`scripts/world/village_npc_spawner.gd`) with distinct roles, colors, scales, and routines
- [x] Implement `AudioManager` (`scripts/autoload/audio_manager.gd`) with legally usable procedural `AudioStreamWAV` voice blips (8 profiles per `research/VOICE_ASSETS.md`) and quest chimes
- [x] Implement `DialogueManager` (`scripts/autoload/dialogue_manager.gd`), JSON dialogue trees (`data/dialogues/*.json` for all 12 NPCs), and `DialogueUI` (`scenes/ui/dialogue_ui.tscn`) with speaker names, typewriter voice blips, and choices
- [x] Implement `QuestManager` (`scripts/autoload/quest_manager.gd`) with 5 village quests, objective tracking (`inspect`, `talk`), rewards (Gold, XP, items), and JSON save/load persistence
- [x] Add HUD Quest Tracker (`scenes/ui/hud.tscn`) and toggleable `QuestLogUI` (`Q` key, `scenes/ui/quest_log_ui.tscn`)
- [x] Verify Phase 3 via automated smoke tests (75/75 passing) and live Compatibility Renderer boot on Intel HD Graphics 4600
- [~] Replace NPC placeholder meshes with Quaternius/KayKit/Vuena GLB models once downloaded into `assets/characters/npcs/`

## Phase 4: Teleport, Gameplay & UI Improvements (COMPLETE)
- [x] Implement `TeleportManager` autoload (`scripts/autoload/teleport_manager.gd`) with async `ResourceLoader.load_threaded_request()` and loading progress
- [x] Build `TransitionOverlay` (`scenes/ui/transition_overlay.tscn`) with smooth fade-out/fade-in and destination loading status
- [x] Upgrade `TeleportMenuUI` (`scenes/ui/teleport_menu_ui.tscn`, `M` key or Waystone) with biome preview cards for all 4 destinations (`Village`, `Forest`, `Mountain`, `Lake`)
- [x] Move Village `TravelWaystone` (`(4.8, 0, -6.5)`) into plain view in Town Square with glowing beacon crown and connect `WaystoneInteract` across all regions
- [x] Upgrade articulated player rig (`LeftElbow`/`RightElbow`, `LeftKnee`/`RightKnee`) and cubic-interpolated `idle`/`walk` (`0.80s`)/`run` (`0.42s`) animations with smooth `0.20s` blending
- [x] Fix washed-out white ground across all 4 scenes (`SPECULAR_DISABLED`, `NoiseTexture2D` grass variation, Reinhard tonemap, balanced `SunLight` `0.92` & color ambient)
- [x] Build Live Mini-Map (`scripts/ui/mini_map_canvas.gd`) in Top-Right HUD + expandable `FullMapUI` (`N` key, `scenes/ui/full_map_ui.tscn`) with destination markers & quick buttons
- [x] Reorganize non-overlapping HUD (Top-Left Quest Tracker, Top-Right Mini-Map & Clock, Bottom-Left Controls, Bottom-Center Prompt, Bottom-Right Stamina)
- [x] Verify all Phase 4 gameplay/UI improvements via smoke tests (118/118 passing) and live Compatibility Renderer boot on Intel HD Graphics 4600

## Phase 5: Forest, Mountain & Lake Locations (Playable Foundations Built — Content Expansion Pending)
- [~] Expand `forest.tscn` (dense/light zones, wildlife, expanded waterfall & exploration objects)
- [~] Expand `mountain.tscn` & `lake.tscn` (deeper trails, wildlife, camp activities & exploration areas)

## Phase 6: Inventory, Save Polish & Weather
- [ ] Inventory system (`InventoryManager` + grid UI)
- [ ] Multi-slot save/load polish and auto-save on region transitions
- [ ] Basic weather system and Main Menu / Settings Menu (Low/Medium/High quality presets)

## Phase 7: Android & PC Controls
- [ ] Virtual joystick, Run button, Interact button, Quest UI button for Android
- [ ] Verify PC + touch control parity

## Phase 8: Test, Optimize & Export
- [ ] Profile on Intel i5 4th Gen integrated graphics & Android device (`<100` draw calls, `30+ FPS`)
- [ ] Install Godot 4.6.2 export templates & configure Windows + Android Gradle export presets
- [ ] Deliver playable Windows `.exe` build and Android `.apk`
