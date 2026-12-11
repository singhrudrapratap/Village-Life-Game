# Development Log — Village Life: Open World

## 2026-12-11 — Phase 1 + Basic Playable Village Prototype (Godot 4.6.2, Compatibility Renderer)

### Summary
Initialized the Godot 4.6.2 project using the **GL Compatibility** renderer (`gl_compatibility` for both desktop and mobile) and built a modular Phase 1 foundation alongside a playable placeholder village (`Oakwood Village`). No Hermes research or asset files were present yet, so temporary low-poly placeholder geometry and procedural animations were created inside `assets/placeholders/` and `scenes/` with clean replacement boundaries for future Hermes integration.

### Implemented Files & Systems
- **Project & Core State**
  - `project.godot`: Configured Compatibility Renderer, ETC2/ASTC texture compression for Android, 2048 directional shadow cap, MSAA off for Intel HD 4600 / mobile performance, and PC input mappings (`move_forward`, `move_backward`, `move_left`, `move_right`, `run`, `interact`, `pause`).
  - `scripts/autoload/game_state.gd`: Central event bus and progression state (`current_location_id`, `is_paused`, `inspected_interactables`, `discovered_locations`, and `virtual_move_vector` / `virtual_run_held` hooks for Phase 7 Android touch controls).
  - `scenes/main.tscn` & `scripts/main.gd`: Root coordinator managing `WorldContainer`, `Player`, `TopDownCameraRig`, `HUD`, and `PauseMenu`, with `load_world()` ready for Phase 4 scene-based teleportation.
- **Player Character & Animations**
  - `scenes/player/player.tscn` & `scripts/player/player_controller.gd`: `CharacterBody3D` player with capsule collision, camera-relative WASD directional movement, smooth acceleration/deceleration, smooth movement-facing rotation, Shift sprint, and `InteractionArea` detection (`E` key).
  - `scenes/player/player_visual_placeholder.tscn` & `scripts/player/player_animator.gd`: Modular placeholder male explorer rig (`VisualRoot`) with `AnimationPlayer` playing blended `idle`, `walk`, and `run` animations. Swapping `VisualRoot` with a Hermes-provided `.glb` character model preserves movement/camera/interaction logic unchanged.
- **Top-Down Camera**
  - `scenes/player/top_down_camera.tscn` & `scripts/camera/top_down_camera.gd`: Smooth exponentially damped angled 3D top-down camera (`base_offset = Vector3(2.4, 12.2, 10.6)`) with subtle velocity look-ahead and mouse-wheel zoom (`0.75x`–`1.35x`).
- **Basic Playable Village & UI**
  - Modular low-poly props in `scenes/world/props/`: `village_house.tscn`, `village_shop.tscn`, `market_stall.tscn`, `village_tree.tscn` (with trunk-only collision and `visibility_range_end = 75.0`).
  - `scenes/world/village.tscn` & `scripts/world/interactable.gd`: Playable `Oakwood Village` featuring dirt/cobble roads, central square, 5 houses, 2 interactive shops (`GeneralStore`, `BakeryShop`), 3-stall market plaza, 16 trees, perimeter fences/boundaries, and interactive landmarks (`VillageWell`, `NoticeBoard`, `TravelWaystone`).
  - `scenes/ui/hud.tscn`, `scripts/ui/hud_controller.gd`, `scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd`: Location/discovery HUD, context `[E]` prompt, toast notifications, and `Escape` pause menu (Resume, Reset to Spawn, Quit).

### Verification & Test Results
- `Godot_v4.6.2-stable_win64_console.exe --headless --path . --import --quit`: Passed (`exit 0`), registered all 7 global `class_name` scripts cleanly.
- `Godot_v4.6.2-stable_win64_console.exe --headless --path . res://tests/smoke_test.tscn`: Passed **25/25** assertions (`exit 0`), verifying scene instantiation, `idle`/`walk`/`run` animation transitions, camera following, `VillageWell` collision blocking, `[E]` interaction recording, and pause/resume.
- `Godot_v4.6.2-stable_win64_console.exe --path . --quit-after 20`: Passed (`exit 0`) on live Intel HD Graphics 4600 (ANGLE OpenGL ES 3.0 / D3D11 Compatibility Renderer) with zero script or shader errors.

### Next Steps / Blockers
- Waiting on Hermes Agent for `HANDOFF.md`, `research/*` design/technical docs, and realistic 3D character/environment/audio assets (`assets/characters/`, `assets/environment/`, `assets/audio/`).
- Once available, integrate Hermes assets without overwriting `research/` files and proceed with Phase 2 polish + Phase 3 (NPCs, dialogue, voice playback, quests).
