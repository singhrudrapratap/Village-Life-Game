# Village Life - Open World: Game Design Document

## 1. Game Overview

**Title:** Village Life - Open World  
**Genre:** 3D Exploration / Life Simulation / Adventure  
**Perspective:** Top-Down Camera (configurable distance/angle)  
**Platforms:** Windows PC, Android  
**Engine:** Godot 4.6+ (Compatibility Renderer)  
**Target Hardware:** Intel i5 4th Gen, 16GB RAM, SSD, No Dedicated GPU (Integrated Intel HD 4400/4600)  
**Art Style:** Realistic-looking low-poly / stylized realism (Quaternius/KayKit aesthetic)  
**Monetization:** Free / Premium (TBD)

---

## 2. Core Gameplay Loop

```
Explore → Discover → Interact → Progress → Unlock → Explore More
```

### 2.1 Primary Activities
1. **Exploration** — Walk/run through village, forest, mountain, lake areas
2. **NPC Interaction** — Conversation, quests, trading, relationships
3. **Quest Completion** — Fetch, explore, talk, deliver, discover
4. **Collection** — Items, lore, achievements, fast-travel points
5. **Progression** — Unlock teleport points, inventory upgrades, areas

### 2.2 Session Structure
- **Short sessions (5-15 min):** Single quest, NPC chat, exploration bite
- **Medium sessions (15-30 min):** Multi-step quest, area exploration
- **Long sessions (30+ min):** Quest chains, full region exploration

---

## 3. World Design

### 3.1 Regions (Separate Scenes for Streaming)

| Region | Scene File | Key Features | Teleport Points |
|--------|------------|--------------|-----------------|
| **Village Center** | `res://scenes/world/village_center.tscn` | Houses, shops, market, town hall, NPCs, quest hub | Village Square, Market, Town Hall |
| **Village Outskirts** | `res://scenes/world/village_outskirts.tscn` | Farms, windmill, roads, forest edge | Farmstead, Road Junction |
| **Forest - East** | `res://scenes/world/forest_east.tscn` | Dense trees, wildlife, waterfall, ruins | Waterfall, Ancient Ruins, Ranger Station |
| **Forest - West** | `res://scenes/world/forest_west.tscn` | Lighter woods, foraging spots, camp | Foraging Glade, Hunter Camp |
| **Mountain Path** | `res://scenes/world/mountain_path.tscn` | Switchbacks, cliffs, caves, vistas | Trailhead, Cave Entrance, Overlook |
| **Lake District** | `res://scenes/world/lake_district.tscn` | Lake (tileable), shore, campsite, fishing | Lakeside Camp, Fishing Pier, Boathouse |

### 3.2 Region Connectivity

```
[Village Center] ←→ [Village Outskirts] ←→ [Forest East] ←→ [Forest West]
       ↓                    ↓                    ↓
  [Teleport Hub]      [Teleport Hub]       [Teleport Hub]
       ↓                    ↓                    ↓
[Mountain Path] ←→ [Lake District] (via mountain pass)
```

- **Seamless feel:** Teleport hubs at region boundaries
- **Fast travel:** Unlocked teleport points (crystals/stones)
- **Loading:** Async background loading with progress UI

### 3.3 Village Details

| Area | Content | NPCs | Quests |
|------|---------|------|--------|
| **Town Square** | Fountain, notice board, teleport crystal | Mayor, Guard, Children | "Welcome to Village", "Notice Board" |
| **Market** | Stalls (food, tools, clothes), scales | Merchants (3-5) | "Market Day", "Missing Goods" |
| **Residential** | Houses (6-8), gardens, wells | Villagers (families, elders) | "Neighborly Help", "Lost Item" |
| **Shops** | General Store, Blacksmith, Apothecary, Tailor | Shopkeepers (4) | "Supply Run", "Custom Order" |
| **Town Hall** | Quest board, archive, teleport hub | Clerk, Archivist | "Village History", "Archive Quest" |
| **Outskirts** | Farm (crops, animals), Windmill, Road | Farmer, Miller, Traveler | "Harvest Help", "Road Repair" |

### 3.4 Forest Details

| Zone | Features | Wildlife | Points of Interest |
|------|----------|----------|-------------------|
| **East (Dense)** | Tall pines, low light, moss | Deer, fox, birds, boar | Waterfall, Ruins, Ranger Station |
| **West (Light)** | Deciduous, clearings, streams | Rabbit, squirrel, herbs | Foraging Glade, Hunter Camp, Old Bridge |
| **Shared** | Trails, signs, hidden paths | — | Teleport crystals (2), Lore stones |

### 3.5 Mountain & Lake Details

| Area | Features | Activities |
|------|----------|------------|
| **Mountain Path** | Switchbacks, cliffs, caves, vistas | Climbing, cave exploration, photography |
| **Lake District** | Tileable lake, shore, campsite, pier | Fishing, swimming, camping, boating |

---

## 4. Player Character

### 4.1 Specification
- **Model:** Quaternius Universal Base Characters → `Regular_Male_FullBody`
- **Appearance:** Realistic male, customizable clothing colors (via shader wear params)
- **Rig:** Humanoid, retargetable to UAL animations
- **Height:** ~1.8m, origin at feet, facing +Z

### 4.2 Movement
| State | Speed | Animation | Input |
|-------|-------|-----------|-------|
| **Walk** | 3.5 m/s | `Walk` (loop) | Left stick / WASD |
| **Run** | 7.0 m/s | `Sprint` (loop) | Hold Shift / Stick click |
| **Idle** | 0 | `Idle` (loop) | No input |
| **Interact** | 0 | `Interact` (once) | E / A button |

### 4.3 Camera
- **Type:** Top-down, orthographic or perspective (configurable)
- **Distance:** 12-18m (zoomable via scroll/pinch)
- **Angle:** 45-60° down, slight rotation follow
- **Smoothing:** Lerp position/rotation (0.1-0.2s)
- **Bounds:** Clamp to region boundaries + margin

### 4.4 Inventory & Save System
- **Inventory:** Grid-based (Tetris-style or list), categories: Items, Quest, Tools, Collectibles
- **Save:** Auto-save on region change, quest completion, sleep; Manual save at teleport crystals
- **Data:** Player stats, position, quest states, inventory, NPC relationships, unlocked teleports

---

## 5. NPC System

### 5.1 NPC Types

| Type | Count | Behavior | Interaction |
|------|-------|----------|-------------|
| **Villagers** | 15-20 | Daily schedule (home/work/social) | Talk, Quest, Trade, Gift |
| **Shopkeepers** | 4 | Fixed location, shop hours | Buy/Sell, Special Orders |
| **Quest Givers** | 5-8 | Fixed or roaming | Quest dialogue tree |
| **Travelers** | 3-5 | Move between regions | Rumors, rare items, quests |
| **Forest/Mountain** | 4-6 | Territorial, patrol | Guidance, warnings, quests |

### 5.2 NPC Technical Design

**Base Scene:** `res://scenes/npc/npc_base.tscn`
```
CharacterBody3D (NPCBase)
├── MeshInstance3D (body + hairstyle swap)
├── AnimationPlayer (UAL animations)
├── AnimationTree (state machine)
├── NavigationAgent3D (pathfinding)
├── Area3D (interaction trigger)
├── Label3D (name/quest marker)
└── NPCData (Resource: name, schedule, dialogue, quests)
```

**Shared Resources:**
- **Single AnimationPlayer** for Vuena blocky NPCs (shared skeleton)
- **AnimationTree** per archetype (villager, guard, merchant)
- **NavigationMesh** baked per region; NPCs use NavigationAgent3D

### 5.3 Daily Schedule System
```gdscript
# NPCSchedule Resource
@export var schedule: Array[ScheduleEntry] = [
    { time: "06:00", location: "home", activity: "sleep" },
    { time: "07:00", location: "kitchen", activity: "eat" },
    { time: "08:00", location: "workplace", activity: "work" },
    { time: "12:00", location: "market", activity: "lunch" },
    { time: "13:00", location: "workplace", activity: "work" },
    { time: "18:00", location: "tavern/square", activity: "social" },
    { time: "22:00", location: "home", activity: "sleep" }
]
```
- Time advances in-game (configurable speed)
- NPCs navigate to schedule locations via NavigationAgent3D
- Player can observe/follow NPCs

### 5.4 Dialogue System

**Structure:** JSON-driven dialogue trees with conditions
```json
{
  "npc_id": "villager_01",
  "dialogues": [
    {
      "id": "greeting",
      "text": "Welcome to our village, traveler!",
      "conditions": { "quest_state": "none" },
      "responses": [
        { "text": "Tell me about the village", "next": "village_info" },
        { "text": "I'm looking for work", "next": "quest_offer" },
        { "text": "Goodbye", "next": "exit" }
      ]
    }
  ]
}
```

**Features:**
- Conditions: quest state, time, relationship, inventory, flags
- Effects: grant quest, give item, change relationship, set flag
- Voice: Easy SFX procedural blips per character archetype
- Localization-ready (external JSON)

### 5.5 Quest System

**Quest Types:**
| Type | Description | Example |
|------|-------------|---------|
| **Fetch** | Collect/deliver items | "Bring 5 herbs to apothecary" |
| **Explore** | Reach location/discover | "Find the waterfall" |
| **Talk** | Speak to NPC(s) | "Talk to the ranger" |
| **Activity** | Perform action | "Fish at the lake", "Mine ore" |
| **Chain** | Multi-step narrative | "The Lost Heirloom" (3-5 steps) |

**Quest Data Structure:**
```gdscript
@export var quest_id: String
@export var title: String
@export var description: String
@export var steps: Array[QuestStep]
@export var rewards: Dictionary  # { "xp": 100, "items": [], "unlock_teleport": "waterfall" }
@export var prerequisites: Array[String]  # quest IDs
```

**Tracking:** Autoload `QuestManager` — persists across scenes, saves to JSON.

---

## 6. Teleportation System

### 6.1 Design Goals
- Load regions on demand (not entire world)
- Fast travel between unlocked points
- Seamless loading with progress UI
- Preserve player state (inventory, quests, stats)

### 6.2 Architecture

```
TeleportManager (Autoload)
├── TeleportPoint (Resource): id, scene_path, spawn_position, region_name, unlocked
├── current_region: String
├── loading_screen: Control (preloaded)
└── Methods:
    request_teleport(point_id)
    load_region_async(scene_path, spawn_pos)
    on_region_loaded()
```

### 6.3 Teleport Points (Per Region)

| Region | Points | Unlock Condition |
|--------|--------|------------------|
| Village Center | Square, Market, Town Hall | Start (Square), Visit (Market, Hall) |
| Village Outskirts | Farmstead, Road Junction | Complete "Harvest Help" |
| Forest East | Waterfall, Ruins, Ranger Station | Reach each location |
| Forest West | Foraging Glade, Hunter Camp | Reach each location |
| Mountain Path | Trailhead, Cave Entrance, Overlook | Reach each location |
| Lake District | Lakeside Camp, Fishing Pier, Boathouse | Reach each location |

### 6.4 Loading Flow

```gdscript
func request_teleport(point_id: String) -> void:
    var point = teleport_points[point_id]
    if not point.unlocked: return
    
    # Show loading screen
    loading_screen.show()
    loading_screen.set_progress(0.0)
    
    # Unload current region (keep autoloads)
    if current_region_scene:
        current_region_scene.queue_free()
        current_region_scene = null
    
    # Async load new region
    ResourceLoader.load_threaded_request(point.scene_path)
    await load_completed(point)
    
func load_completed(point) -> void:
    var scene = ResourceLoader.load_threaded_get(point.scene_path)
    current_region_scene = scene.instantiate()
    get_tree().root.add_child(current_region_scene)
    
    # Position player
    player.global_position = point.spawn_position
    camera.global_position = point.camera_position
    
    # Update state
    current_region = point.region_name
    save_game()  # Auto-save on region change
    
    loading_screen.hide()
```

### 6.5 Background Loading Details
- **ResourceLoader.load_threaded_request()** — non-blocking
- **Progress polling** — `ResourceLoader.load_threaded_get_status()` for loading bar
- **Scene instantiation** — on main thread after load complete
- **Player persistence** — Player scene is Autoload (singleton) or re-parented
- **Memory management** — previous region freed; textures/meshes cached by Godot

---

## 7. Audio Design

### 7.1 Audio Buses
| Bus | Purpose | Effects |
|-----|---------|---------|
| **Master** | Final mix | Limiter, EQ |
| **Music** | Background tracks | Reverb (subtle), Volume |
| **Ambience** | Region ambience (forest, village, lake) | Reverb, Low-pass, Volume |
| **SFX** | Footsteps, UI, interactions | Pitch variation, Volume |
| **Voice** | Dialogue blips (Easy SFX) | High-pass, Volume |

### 7.2 Ambience per Region
| Region | Ambience Layers |
|--------|-----------------|
| Village | Distant chatter, rooster, hammer, wind in trees |
| Forest | Birds, wind, rustle, water (stream/waterfall), insects |
| Mountain | Wind, rockfall, eagle, silence |
| Lake | Water lapping, frogs, birds, wind |

### 7.3 Footstep System
- **Surface detection:** Raycast down → get surface material → play matching SFX
- **Materials:** Grass, dirt, stone, wood, water, gravel
- **Variation:** 4-6 variants per material, random pitch ±10%

---

## 8. Visual Design

### 8.1 Lighting
- **Primary:** Baked LightmapGI for static geometry (village, terrain)
- **Dynamic:** Single DirectionalLight3D (sun) with time-of-day rotation
- **Shadows:** Cascaded shadow maps (CSM) — reduced resolution for mobile
- **Sky:** Procedural Sky (PhysicalSkyMaterial) + HDRI for reflections
- **Mobile:** Disable HDR, use debanding (Godot 4.6+)

### 8.2 Post-Processing (Minimal for Performance)
- **Tonemap:** Reinhard (Compatibility renderer default)
- **Debanding:** Enabled (Project Settings → Rendering → Environment → Debanding)
- **Bloom:** Disabled (or subtle threshold-based)
- **DOF:** Disabled
- **Vignette:** Subtle shader-based

### 8.3 LOD System
| Distance | Detail Level |
|----------|--------------|
| 0-15m | High (full mesh, all maps) |
| 15-40m | Medium (reduced tris, no displacement) |
| 40m+ | Low (billboard/impostor for trees, simple mesh) |

---

## 9. UI/UX Design

### 9.1 HUD (Minimal)
- **Top-left:** Quest tracker (current objective)
- **Top-right:** Time of day, quick-save indicator
- **Bottom-center:** Interaction prompt (contextual)
- **Bottom-right:** Run indicator (stamina optional)

### 9.2 Menus
| Menu | Access | Content |
|------|--------|---------|
| **Pause/Menu** | Esc / Start | Resume, Save, Load, Settings, Quit |
| **Inventory** | Tab / I | Grid/list, categories, item details |
| **Quest Log** | Q / L | Active/completed, objectives, map |
| **Map/Teleport** | M | Region map, unlocked teleport points |
| **Dialogue** | Auto on interact | Portrait, text, responses, voice blips |
| **Settings** | Menu | Graphics, Audio, Controls, Language |

### 9.3 Graphics Settings (Scalability)
| Preset | Shadows | Texture Quality | View Distance | LOD Bias | Resolution Scale |
|--------|---------|-----------------|---------------|----------|------------------|
| **Low** | Off | 256px | 50m | +2 | 0.5x (720p→360p) |
| **Medium** | Low (512) | 512px | 100m | 0 | 0.75x |
| **High** | Medium (1024) | 1K | 200m | -1 | 1.0x |

---

## 10. Technical Specifications

### 10.1 Project Settings (Key)
```ini
[rendering]
rendering_method = "compatibility"
environment/defaults/hdr_enabled = false
shadows/atlas_size = 1024
scaling_3d/mode = "fsr"
scaling_3d/fsr_sharpness = 0.5
occlusion_culling/enabled = true

[physics]
common/physics_ticks_per_second = 60

[input]
# Map actions: move, run, interact, menu, inventory, map, teleport
```

### 10.2 Autoloads (Singletons)
| Name | Script | Purpose |
|------|--------|---------|
| **GameManager** | `scripts/autoload/game_manager.gd` | Global state, save/load, settings |
| **QuestManager** | `scripts/autoload/quest_manager.gd` | Quest tracking, persistence |
| **TeleportManager** | `scripts/autoload/teleport_manager.gd` | Region loading, fast travel |
| **AudioManager** | `scripts/autoload/audio_manager.gd` | Bus control, ambience, SFX |
| **DialogueManager** | `scripts/autoload/dialogue_manager.gd` | Dialogue tree processing |
| **TimeManager** | `scripts/autoload/time_manager.gd` | In-game time, NPC schedules |
| **PlayerData** | `scripts/autoload/player_data.gd` | Stats, inventory, relationships |

### 10.3 Scene Structure Per Region
```
RegionRoot (Node3D)
├── Environment (WorldEnvironment + LightmapGI)
├── Navigation (NavigationRegion3D + baked NavigationMesh)
├── Terrain (StaticBody3D + Collision + MeshInstance3D)
├── Buildings/Props (instanced from library scenes)
├── NPCs (instanced NPCBase with NPCData resources)
├── TeleportPoints (Area3D + TeleportPoint resource)
├── QuestTriggers (Area3D + script)
├── Ambience (AudioStreamPlayer3D per zone)
└── SpawnPoints (Marker3D for player entry)
```

---

## 11. Development Phases

### Phase 1: Core Systems (Weeks 1-3)
- [ ] Player controller (move, run, camera, input)
- [ ] Basic NPC (idle, walk, interact trigger)
- [ ] Dialogue system (JSON, UI, conditions)
- [ ] Quest system (data, tracking, rewards)
- [ ] Save/Load (JSON, autoload persistence)

### Phase 2: World Building (Weeks 4-6)
- [ ] Village scene (modular MegaKit, navmesh, NPCs)
- [ ] Forest scene (trees, terrain, navmesh, ambience)
- [ ] Mountain/Lake scenes
- [ ] Teleport system (async loading, UI)
- [ ] Lighting bake (LightmapGI)

### Phase 3: Content & Polish (Weeks 7-10)
- [ ] Quest content (20+ quests across regions)
- [ ] NPC schedules & dialogues
- [ ] Inventory UI
- [ ] Map/Teleport UI
- [ ] Audio integration (ambience, footsteps, blips)
- [ ] Graphics settings menu
- [ ] Android build & optimization

### Phase 4: Testing & Release (Weeks 11-12)
- [ ] Playtesting (PC + Android)
- [ ] Performance profiling
- [ ] Bug fixes
- [ ] Store preparation

---

## 12. Asset Integration Notes

### 12.1 Character Setup
1. Import `Regular_Male_FullBody.glb` → create `Player.tscn` (CharacterBody3D)
2. Add AnimationPlayer → link UAL animations (Walk, Sprint, Idle, Jump)
3. AnimationTree → StateMachine: Idle ↔ Walk ↔ Sprint, Jump (one-shot)
4. Script: `PlayerController.gd` — input, movement, animation blending

### 12.2 NPC Setup
1. Create `NPCBase.tscn` with shared structure
2. For Quaternius NPCs: swap hairstyle MeshInstance3D at runtime
3. For Vuena NPCs: share single AnimationPlayer resource
4. Assign `NPCData` resource per NPC (name, schedule, dialogue, quests)

### 12.3 Village Construction
1. Open Quaternius MegaKit Godot project → copy needed scenes
2. Use GridMap for modular pieces OR hand-place for hero buildings
3. Bake NavigationMesh for entire village
4. Place NPCs with NPCData resources
5. Add TeleportPoints at key locations

### 12.4 Forest Construction
1. Use KayKit/Amir trees → MultiMeshInstance3D for forests (performance)
2. Scatter rocks/bushes with MultiMesh or manual placement
3. Bake NavigationMesh (avoid dense tree trunks)
4. Add ambience AudioStreamPlayer3D zones

### 12.5 Lake Construction
1. Import Lake Plane GLB
2. Duplicate/rotate to form lake shape
3. Add water shader (simple transparency + normal scroll)
4. Place shore props (rocks, reeds, cattails from Gobkit)

---

## 13. Risk Mitigation

| Risk | Impact | Mitigation |
|------|--------|------------|
| **Android performance** | Low FPS on target hardware | Compatibility renderer, LOD, texture limits, profiling early |
| **Scene loading stutter** | Visible freeze on teleport | Background loading + loading screen, preload adjacent regions |
| **NPC navigation issues** | Stuck NPCs | NavMesh debug, fallback paths, schedule validation |
| **Asset license issues** | Legal problems | All assets verified CC0, license files stored |
| **Scope creep** | Delayed delivery | Fixed quest count, fixed region count, phased delivery |
| **Save/load corruption** | Lost progress | Versioned save schema, backup saves, validation |

---

## 14. Definition of Done (Per Feature)

- [ ] Implemented in Godot 4.6+
- [ ] Tested on Windows (Intel HD 4400 equivalent)
- [ ] Tested on Android (API 24+, Vulkan/OpenGL ES 3.0)
- [ ] Runs at 30+ FPS on target hardware (Low preset)
- [ ] No console errors/warnings
- [ ] Save/load works across sessions
- [ ] Asset licenses documented
- [ ] Code follows GDScript style guide

---

*Game Design Document v1.0 — For Antigravity implementation reference.*