# Project Tasks — Village Life: Open World

## Status Legend
- `[x]` Complete
- `[~]` In Progress / Prototype Complete (pending Hermes assets)
- `[ ]` Pending

---

## Pre-Production & Research (Hermes Agent)
- [ ] `HANDOFF.md` received from Hermes
- [ ] `research/GAME_DESIGN_DOCUMENT.md` received
- [ ] `research/RESEARCH_REPORT.md` received
- [ ] `research/ASSET_INVENTORY.md` received
- [ ] `research/TECHNICAL_PLAN.md` received

## Phase 1: Project, Player & Camera
- [x] Initialize Godot 4.6.2 project with GL Compatibility renderer
- [x] Initialize Git repository and `.gitignore`
- [x] Create modular project folder structure (`scenes/`, `scripts/`, `assets/`, `tests/`)
- [x] Implement `GameState` autoload and input mappings (WASD, Shift, E, Esc)
- [x] Build modular placeholder male character rig with `idle`, `walk`, and `run` animations
- [x] Implement `PlayerController` (smooth directional movement, rotation, collision, interaction detection)
- [x] Implement `TopDownCamera` (angled 3D top-down, smooth follow, look-ahead, zoom)
- [x] Verify Phase 1 via headless smoke tests and live Compatibility Renderer boot

## Phase 2: Playable Village
- [x] Create modular village prop scenes (`village_house`, `village_shop`, `market_stall`, `village_tree`)
- [x] Build basic playable `village.tscn` with roads, square, houses, shops, market, trees, boundaries, and interactables
- [x] Build basic HUD (location label, controls hint, interaction prompt, toast) and `PauseMenu`
- [~] Integrate Hermes realistic village 3D models, textures, and character `.glb` when delivered

## Phase 3: NPCs, Dialogue & Quests
- [ ] NPC walking routines / patrol paths (low count for performance)
- [ ] NPC interaction & dialogue UI
- [ ] Voice playback support
- [ ] Quest giving, quest tracker UI, completion, and rewards

## Phase 4: Teleport System
- [ ] Build Teleport Menu UI (`Village`, `Forest`, `Mountain`, `Lake`)
- [ ] Connect `TravelWaystone` / menu to `MainGame.load_world()`
- [ ] Preserve player progress and state across scene transitions

## Phase 5: Forest, Mountain & Lake Locations
- [ ] Create `forest.tscn` (trees, grass, wildlife, waterfall, exploration objects)
- [ ] Create `mountain_lake.tscn` / separate `mountain.tscn` & `lake.tscn` (terrain, lake, small camp, exploration areas)

## Phase 6: Inventory, Save System, Day/Night & Weather
- [ ] Inventory system & UI
- [ ] Save and load persistence (`user://`)
- [ ] Lightweight day/night cycle and basic weather
- [ ] Main menu & Settings menu (graphics/shadows/audio)

## Phase 7: Android & PC Controls
- [ ] Virtual joystick, Run button, Interact button, Quest UI button for Android
- [ ] Verify PC + touch control parity

## Phase 8: Test, Optimize & Export
- [ ] Profile on Intel i5 4th Gen integrated graphics & Android device
- [ ] Install Godot 4.6.2 export templates & configure Windows + Android export presets
- [ ] Deliver playable Windows `.exe` build and Android `.apk`
