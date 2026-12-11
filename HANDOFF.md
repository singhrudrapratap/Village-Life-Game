# HANDOFF: Village Life - Open World Research Package

**Prepared for:** Antigravity (Implementation Agent)  
**Prepared by:** Research Director & Technical Research Agent  
**Date:** December 2026  
**Version:** 1.0

---

## 🎯 Purpose

This handoff package contains all verified research, asset sources, technical specifications, and implementation guidance needed to build **Village Life - Open World** in Godot 4. No duplicate code should be written — use this research as the single source of truth.

---

## 📦 Delivered Files

| File | Description | Priority |
|------|-------------|----------|
| `RESEARCH_REPORT.md` | Comprehensive asset research + technical findings | **Critical** |
| `ASSET_INVENTORY.md` | Detailed asset catalog with import instructions | **Critical** |
| `GAME_DESIGN_DOCUMENT.md` | Game vision, world design, systems, phases | **Critical** |
| `TECHNICAL_PLAN.md` | Architecture, system specs, scene standards, Android config | **Critical** |
| `NPC_DESIGN.md` | 37 NPCs, archetypes, schedules, dialogue, relationships | **Critical** |
| `VOICE_ASSETS.md` | Procedural voice blips (Easy SFX), SFX, ambience, buses | **High** |
| `TASKS.md` | Prioritized implementation task breakdown | **Critical** |

---

## ✅ Verified Asset Sources (All CC0 / Permissive)

### Characters & Animations
| Asset | Source | Format | Key Detail |
|-------|--------|--------|------------|
| **Universal Base Characters** | https://quaternius.itch.io/universal-base-characters | GLB/FBX/OBJ/BLEND | 6 bases × 20 hairstyles, Godot project included |
| **Universal Animation Library** | https://quaternius.itch.io/universal-animation-library | GLB/FBX | 45 clips (walk/jog/sprint/jump/sit/crouch/combat), Godot ready |
| **KayKit Adventurers** | https://kaylousberg.itch.io/kaykit-adventurers | GLB/FBX | 5 chars + 25 accessories, 133 anim pack separate |
| **Vuena Blocky Characters** | https://github.com/Vuena/free-low-poly-characters-cc0 | GLB/FBX | 8 chars, **shared 22-bone skeleton**, 10 anims each |
| **EvonX Free Characters** | https://evonx.ai/free-game-assets/3d-character-models | GLB | 8 archetypes, 24-bone rig, 12 anims each |

### Village Buildings
| Asset | Source | Format | Key Detail |
|-------|--------|--------|------------|
| **Medieval Village MegaKit** | https://quaternius.itch.io/medieval-village-megakit | GLB/FBX/OBJ | 300+ modular pieces, **Godot project with shaders** |
| **Kenney Building Kit** | https://kenney.nl/assets/building-kit | OBJ/FBX/GLTF | ~80 modular pieces, animated doors |

### Forest & Nature
| Asset | Source | Format | Key Detail |
|-------|--------|--------|------------|
| **KayKit Forest Nature Pack** | https://kaylousberg.itch.io/kaykit-forest | GLB/FBX/OBJ | 200+ unique (1500+ with recolors) |
| **Amir Forest Nature Pack** | https://ahmedamirdev.itch.io/amir-forest-nature-pack | GLB/FBX/BLEND | 200+ models, biome-organized |
| **Polyy.AI Trees** | https://polyyai.itch.io/3d-coniferous-trees-pack | GLB | 65 conifers + 14 deciduous, PBR |

### Mountain & Lake
| Asset | Source | Format | Key Detail |
|-------|--------|--------|------------|
| **Gobkit Nature Kit** | https://gobkit.itch.io/gobkit-free-low-poly-nature-kit-41-cc0-environment-assets-glb | GLB | 41 props: mountains, hills, cliffs, rocks |
| **Lake Plane** | https://grab3d.com/models/nature/lake-plane/ | GLB/FBX/BLEND | **Tileable 4×4m lake**, chains infinitely |

### Textures & HDRIs
| Asset | Source | License | Integration |
|-------|--------|---------|-------------|
| **ambientCG** | https://ambientcg.com/ | CC0 | **Assets2Godot plugin** (drag-drop → auto .tres) |
| **Poly Haven** | https://polyhaven.com/ | CC0 | Assets2Godot or manual |

### Audio
| Asset | Source | License | Note |
|-------|--------|---------|------|
| **Kenney Audio Packs** | Godot AssetLib (IDs: 793, 795, 796, 245, 246, 247) | CC0 | Pre-packaged for Godot |
| **Easy SFX** | https://github.com/Saladin2020/easysfx | MIT | **Procedural voice blips + SFX** |
| **SFXMint** | https://github.com/sfxmint/sfxmint-godot | MIT/CC0 | Editor plugin for sound search |
| **SpritePilot** | https://spritepilot.com/free-game-assets/sound-effects | CC0 | 150 SFX, WAV/OGG/MP3 |

### Godot Plugins
| Plugin | Source | License | Purpose |
|--------|--------|---------|---------|
| **Assets2Godot** | https://github.com/ikonnow/Assets2Godot | GPLv2 | Multi-source asset browser |
| **AmbientCG Plugin** | https://github.com/VenitStudios/AmbientCG | MIT | Auto-import PBR materials |
| **Scene Manager Tool** | AssetLib ID 1582 | Community | Scene transitions, loading |

---

## 🏗️ Technical Architecture Summary

### Renderer: **Compatibility (GL Compatibility)**
- **Why:** Best for Intel HD 4400/4600 (i5 4th Gen) + Android low-end (OpenGL ES 3.0)
- **Setting:** `rendering/rendering_method = "compatibility"`
- **Mobile:** Android 7.0+ minimum

### Scene Structure: **Region-per-Scene + Async Loading**
- 6 region scenes (Village Center, Outskirts, Forest East/West, Mountain, Lake)
- `TeleportManager` autoload handles `ResourceLoader.load_threaded_request()`
- Loading screen with progress bar
- Player + Autoloads persist across regions

### Core Autoloads (Singletons)
```
GameManager → QuestManager → TeleportManager → InventoryManager
DialogueManager → NPCManager → TimeManager → AudioManager
RelationshipManager → TravelerSpawner
```

### NPC System
- **37 NPCs** across 8 archetypes
- Quaternius base + hairstyle swap for visual variety
- Vuena shared AnimationPlayer for travelers (optimization)
- Schedule-driven (TimeManager triggers hourly updates)
- Relationship system (-100 to 100, 6 tiers)

### Voice: **Procedural Blips (Easy SFX)**
- 8 voice profiles (elder, adult_male, adult_female, child, gruff, cheerful, mysterious, traveler)
- Zero localization cost, ~50KB total
- Integrated via `DialogueComponent` on NPCs

---

## 🎮 Game Scope (Fixed for v1.0)

| Element | Count | Status |
|---------|-------|--------|
| Regions | 6 | Defined |
| NPCs | 37 | Designed |
| Quests | 20+ | Outlined |
| Teleport Points | 18 | Located |
| Shopkeepers | 4 | Inventoried |
| Hours of Content | 3-5 | Estimated |

---

## ⚡ Critical Implementation Notes

### 1. Asset Import Order
```bash
# 1. Core characters
res://assets/characters/player/Regular_Male_FullBody.glb
res://assets/characters/npcs/quaternius/Universal_Base_Characters/

# 2. Animations
res://assets/animations/ual/UAL1_Standard.glb

# 3. Village (MegaKit Godot project → copy scenes)
res://assets/environment/village/Medieval_Village_MegaKit/

# 4. Nature (MultiMesh for performance!)
res://assets/environment/forest/KayKit_Forest/
res://assets/environment/forest/Amir_Forest/

# 5. Mountain/Lake
res://assets/environment/mountain/Gobkit_Nature/
res://assets/environment/mountain/Lake_Plane.glb

# 6. Materials (Assets2Godot → drag from ambientCG tab)
res://assets/materials/

# 7. Audio
res://addons/easysfx/  (plugin)
res://addons/kenney-*/  (AssetLib)
```

### 2. Performance Budgets (Target: 30 FPS on i5 4th Gen / Android Low-End)
- Draw calls: < 100 (use MultiMeshInstance3D for trees/grass)
- Triangles/frame: < 500k
- Texture memory: < 256MB (128MB mobile)
- Shadow map: 1024² (512² Low preset)
- LOD: 3 levels (full → reduced → billboard)

### 3. Android Export Checklist
- [ ] Compatibility renderer
- [ ] Gradle build enabled (Godot 4.6+)
- [ ] Graphics settings menu (Low/Med/High presets)
- [ ] Save/load tested on app pause/resume
- [ ] Audio focus handling

---

## 🔄 Communication Protocol

### Update HANDOFF.md When:
- New asset source verified → add to ASSET_INVENTORY.md + this file
- Technical decision changed → update TECHNICAL_PLAN.md + this file
- NPC design modified → update NPC_DESIGN.md + this file
- Blocking issue found → add to TASKS.md with "BLOCKED" tag

### File-Based Communication:
- **Antigravity writes:** Progress updates in `TASKS.md` (checkboxes, notes)
- **Researcher reads:** `TASKS.md` for status, blockers
- **Researcher writes:** New research in relevant `.md` files + this HANDOFF.md

---

## 📋 Immediate Next Steps for Antigravity

### Week 1: Foundation
1. [ ] Create Godot 4.6+ project, set Compatibility renderer
2. [ ] Set up autoloads (GameManager, QuestManager, TeleportManager, AudioManager)
3. [ ] Import player character + UAL animations → PlayerController
4. [ ] Implement top-down camera + movement (walk/run)
5. [ ] Basic save/load (JSON) + auto-save on region change

### Week 2: NPC & Dialogue Core
1. [ ] NPCBase scene + NPCController + AnimationTree
2. [ ] NPCData resource + Schedule system (TimeManager integration)
3. [ ] DialogueManager + JSON dialogue format
4. [ ] Easy SFX integration → voice blips in dialogue
5. [ ] Test: NPC walks schedule, interacts, dialogue works

### Week 3: World Building
1. [ ] Village Center scene (MegaKit, NavMesh, NPCs, Teleports)
2. [ ] Forest East scene (MultiMesh trees, ambience)
3. [ ] Teleport system with loading screen
4. [ ] LightmapGI bake for village
5. [ ] Test: Teleport between Village ↔ Forest

### Week 4+: Content & Polish
- Remaining regions, quests, inventory UI, map, graphics settings, Android build

---

## ❓ Known Decisions Needing Confirmation

| Decision | Options | Researcher Recommendation |
|----------|---------|---------------------------|
| **Player customization** | Color shader only / Full gear visual | Start with shader color overrides (Quaternius wear params) |
| **Stamina for running** | Yes (depletes) / No (unlimited) | No stamina — simplifies mobile UX |
| **Day/night cycle speed** | 24min = 24h / 48min = 24h | 24min = 24h (1h real = 1 day game) |
| **Combat system** | None / Simple (tools as weapons) / Full | None for v1.0 — exploration focus |
| **Farming/crafting** | v1.0 / Post-launch | Post-launch — scope control |

---

## 📞 Contact & Escalation

- **Technical questions:** Update `TASKS.md` with question → Researcher responds in file
- **Asset issues:** Document in `ASSET_INVENTORY.md` → Researcher verifies alternative
- **Scope changes:** Discuss → Update `GAME_DESIGN_DOCUMENT.md` + `TASKS.md`
- **Blockers:** Mark in `TASKS.md` with `🚫 BLOCKED` → Researcher prioritizes resolution

---

*Handoff v1.0 — All research verified. Begin implementation with Phase 1 tasks in TASKS.md.*