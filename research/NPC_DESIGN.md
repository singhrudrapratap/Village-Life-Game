# Village Life - Open World: NPC Design Document

## 1. NPC System Overview

### 1.1 Design Goals
- **Believable daily life** — NPCs follow schedules, react to time/weather
- **Meaningful interaction** — Dialogue, quests, trading, relationships
- **Performance scalable** — Shared resources, instancing, LOD for distant NPCs
- **Content-rich** — 30+ unique NPCs across 6 regions with distinct personalities

### 1.2 NPC Categories

| Category | Count | Regions | Purpose |
|----------|-------|---------|---------|
| **Core Villagers** | 12 | Village Center, Outskirts | Daily life, quests, atmosphere |
| **Shopkeepers** | 4 | Village Center | Economy, gear, consumables |
| **Quest Givers** | 8 | All regions | Progression, narrative |
| **Service NPCs** | 3 | Village Center | Teleport, save, fast travel |
| **Wilderness NPCs** | 6 | Forest, Mountain, Lake | Guidance, lore, unique quests |
| **Travelers** | 4 | Roaming | Dynamic events, rumors, rare items |
| **Total** | **37** | | |

---

## 2. NPC Archetypes & Technical Implementation

### 2.1 Archetype Definitions

| Archetype | Animation Set | Schedule Complexity | Interaction Depth | Model Source |
|-----------|---------------|---------------------|-------------------|--------------|
| **Villager** | Full UAL (idle, walk, sit, work, social, sleep) | High (7+ entries) | Dialogue, quest, gift, relationship | Quaternius Base |
| **Guard** | Walk, idle, alert, interact | Medium (patrol route) | Dialogue, directions, safety | Quaternius Base |
| **Merchant** | Idle, interact, work (craft) | Medium (shop hours) | Shop UI, special orders, barter | Quaternius Base |
| **Elder** | Idle, sit, walk (slow) | Low (plaza/home) | Lore, major quests, wisdom | Quaternius Base (teen/elder) |
| **Child** | Idle, walk, run, play, sit | Medium (school/play/home) | Simple dialogue, hide & seek | Quaternius Base (teen) |
| **Ranger** | Walk, idle, crouch, track | Medium (patrol forest) | Guidance, hunting quests | Quaternius Base |
| **Hermit** | Idle, sit, work (craft) | Low (fixed location) | Mysterious quests, rare items | Quaternius Base |
| **Traveler** | Walk, idle, sit, eat | Dynamic (roams regions) | Rumors, trades, temporary quests | Vuena Blocky |

### 2.2 Model Assignment Strategy

**Quaternius Universal Base Characters** (Primary):
- 6 base models × 20 hairstyles = 120 visual variants
- Used for: All villagers, guards, merchants, elders, children, rangers, hermits
- **Runtime hairstyle swap:** `MeshInstance3D` child replaced via `NPCData.hairstyle_mesh`

**Vuena Blocky Characters** (Secondary - Travelers):
- 8 archetypes, shared skeleton
- Used for: Travelers, generic wilderness NPCs
- **Shared AnimationPlayer:** Single resource instanced across all Vuena NPCs

**KayKit Adventurers** (Tertiary - Unique NPCs):
- 5 base + accessories
- Used for: Special named NPCs (blacksmith, apothecary, mayor)
- **Accessory system:** Hat, backpack, weapon as child `MeshInstance3D` toggled

---

## 3. NPC Data Architecture

### 3.1 NPCData Resource Structure
```gdscript
@tool
class_name NPCData extends Resource

# Identity
@export var npc_id: String  # unique: "villager_miller_01"
@export var display_name: String  # "Miller Otto"
@export var archetype: String  # villager, guard, merchant, elder, child, ranger, hermit, traveler
@export var biography: String  # lore/backstory for dialogue flavor

# Visual
@export var body_variant: String  # "Regular_Male", "Regular_Female", "Teen_Male", etc.
@export var hairstyle_mesh: PackedScene  # optional Quaternius hairstyle
@export var accessories: Array[PackedScene]  # hats, bags, tools (KayKit)
@export var color_overrides: Dictionary  # shader params: {"shirt_color": Color, "pants_color": Color}

# Behavior
@export var schedule: Array[ScheduleEntry]
@export var home_marker: String  # NodePath to home Marker3D
@export var work_marker: String  # NodePath to workplace Marker3D
@export var social_markers: Array[String]  # NodePaths for social time
@export var patrol_route: Array[String]  # for guards/rangers
@export var wander_radius: float = 0.0  # for dynamic wander

# Interaction
@export var dialogue_id: String  # e.g., "dialogues/villager_miller_01.json"
@export var quest_ids: Array[String]  # quests this NPC gives/starts
@export var shop_inventory: Array[ShopEntry]  # if merchant
@export var relationship_base: int = 0  # -100 to 100
@export var relationship_decay_per_day: float = 0.5
@export var gift_preferences: Dictionary  # {"loves": [], "likes": [], "dislikes": [], "hates": []}

# Technical
@export var use_shared_animations: bool = false  # Vuena optimization
@export var lod_distance: float = 30.0  # switch to billboard/impostor
@export var cull_distance: float = 100.0  # disable completely
```

### 3.2 ScheduleEntry Structure
```gdscript
class ScheduleEntry:
    var time: String  # "06:30" (24h format)
    var activity: String  # sleep, eat, work, social, patrol, wander, craft, pray
    var target: String  # Marker3D name or "home"/"work"/"plaza"/"tavern"/"random"
    var animation: String  # AnimationTree state: Idle, Walk, Sit, Work, Sleep, Eat
    var duration_minutes: int = 60  # how long before next schedule check
    var conditions: Dictionary  # optional: {"weather": "sunny", "quest_state": "active"}
```

### 3.3 ShopEntry Structure
```gdscript
class ShopEntry:
    var item_id: String
    var stock: int = -1  # -1 = infinite
    var restock_schedule: String  # "daily", "weekly", "never"
    var price_modifier: float = 1.0
    var requires_quest: String = ""  # quest_id to unlock
    var requires_relationship: int = 0  # min relationship
```

---

## 4. Core Villager NPCs (12)

### 4.1 Village Center Residents

| NPC ID | Name | Archetype | Role | Schedule Highlights | Key Quests |
|--------|------|-----------|------|---------------------|------------|
| `villager_mayor_01` | Mayor Aldric | Elder | Village leader | 08:00 Town Hall, 12:00 Plaza, 18:00 Tavern | "Village Charter", "Festival Planning" |
| `villager_clerk_01` | Clerk Rowan | Villager | Quest board, archives | 07:00 Town Hall, 13:00 Market, 19:00 Home | "Lost Records", "Archive Duty" |
| `villager_guard_01` | Captain Varen | Guard | Security, directions | 06:00 Barracks, 10:00 Patrol, 14:00 Gate, 22:00 Barracks | "Night Watch", "Missing Patrol" |
| `villager_guard_02` | Guard Mara | Guard | Patrol, assistance | 06:00 Barracks, 10:00 Patrol Square, 14:00 Market, 22:00 Barracks | "Market Peace", "Lost Child" |
| `villager_child_01` | Pip | Child | Play, school | 07:00 Home, 08:00 School, 13:00 Plaza, 16:00 Forest Edge, 20:00 Home | "Hide & Seek", "Lost Toy" |
| `villager_child_02` | Lina | Child | Play, chores | 07:00 Home, 08:00 School, 13:00 Well, 16:00 Bakery, 20:00 Home | "Berry Delivery", "Cat Rescue" |
| `villager_elder_01` | Grandma Willow | Elder | Lore, wisdom | 08:00 Plaza (storytelling), 14:00 Garden, 18:00 Hearth | "Ancient History", "Herbal Remedy" |
| `villager_farmer_01` | Farmer Torek | Villager | Crops, market | 05:00 Fields, 11:00 Market, 14:00 Fields, 19:00 Home | "Harvest Help", "Pest Control" |

### 4.2 Village Outskirts Residents

| NPC ID | Name | Archetype | Role | Schedule Highlights | Key Quests |
|--------|------|-----------|------|---------------------|------------|
| `villager_miller_01` | Miller Otto | Villager | Windmill, flour | 05:30 Windmill, 12:00 Market, 15:00 Windmill, 20:00 Home | "Grain Shortage", "Mill Repair" |
| `villager_herbalist_01` | Herbalist Nyla | Villager | Herbs, potions | 06:00 Garden, 10:00 Forest (forage), 15:00 Shop, 19:00 Home | "Rare Herb", "Cure Sickness" |
| `villager_blacksmith_01` | Smith Bran | Merchant | Tools, weapons | 07:00 Forge, 12:00 Market (sell), 16:00 Forge, 20:00 Home | "Custom Blade", "Ore Delivery" |
| `villager_traveler_01` | Traveler Kael | Traveler | Rumors, rare goods | Dynamic: moves between regions every 2-3 days | "Distant News", "Exotic Goods" |

---

## 5. Shopkeeper NPCs (4)

### 5.1 Shop Data

| NPC ID | Name | Shop Type | Inventory Focus | Special Features |
|--------|------|-----------|-----------------|------------------|
| `merchant_general_01` | Mara | General Store | Food, tools, rope, lanterns, basic mats | Daily specials, buyback |
| `merchant_blacksmith_01` | Bran | Blacksmith | Weapons, tools, armor, repair | Custom orders (quest), upgrade paths |
| `merchant_apothecary_01` | Elara | Apothecary | Potions, herbs, bandages, antidotes | Recipe discovery, bulk discount |
| `merchant_tailor_01` | Pieter | Tailor | Clothing, bags, cloaks, dye | Color customization, wearable cosmetics |

### 5.2 Shop Interaction Flow
```
Player interacts → ShopUI opens
├── Buy Tab: Item list (filter by category), price, stock, description
├── Sell Tab: Player inventory → filtered sellable items, price
├── Special Orders Tab: (Blacksmith) Quest-gated items, materials needed, time
└── Talk: Dialogue → relationship, rumors, quest hints
```

---

## 6. Wilderness NPCs (6)

| NPC ID | Name | Region | Archetype | Role | Unique Mechanics |
|--------|------|--------|-----------|------|------------------|
| `npc_ranger_01` | Ranger Thorne | Forest East | Ranger | Patrol, guidance, wildlife | Animal tracking (shows nearby fauna), survival tips |
| `npc_ranger_02` | Ranger Sylva | Forest West | Ranger | Patrol, foraging quests | Plant identification, foraging spots marked |
| `npc_hermit_01` | Old Joren | Mountain Path | Hermit | Cave hermit, lore keeper | Riddle quests, ancient map fragments |
| `npc_fisher_01` | Fisher Dana | Lake District | Villager | Fishing, lakeside camp | Fishing mini-game teacher, rare fish quests |
| `npc_hunter_01` | Hunter Branwen | Forest East | Villager | Hunting, tracking | Trophy system, beast knowledge |
| `npc_camper_01` | Camper Milo | Lake District | Traveler | Temporary camp, stories | Nightly campfire (buff), travel tales |

---

## 7. Traveler NPCs (4) — Dynamic/Roaming

### 7.1 Traveler System
- **Spawner:** `TravelerSpawner` autoload manages pool
- **Route:** Pre-defined region sequence with stay duration
- **Schedule:** Generated at spawn based on route
- **Despawn:** After completing route or 7 in-game days

| NPC ID | Name | Archetype | Route | Specialty |
|--------|------|-----------|-------|-----------|
| `traveler_merchant_01` | Trader Vex | Traveler | Village → Forest East → Mountain → Lake → Village | Rare materials, exotic seeds |
| `traveler_bard_01` | Bard Lyra | Traveler | Village → Forest West → Lake → Village | Songs (buffs), lore, rumors |
| `traveler_scholar_01` | Scholar Arin | Traveler | Village → Mountain → Forest East → Village | Ancient scripts, ruin locations |
| `traveler_mystic_01` | Mystic Ora | Traveler | Lake → Forest West → Mountain → Village | Blessings (temp buffs), divination |

---

## 8. NPC Relationship System

### 8.1 Relationship Tiers
| Tier | Range | Effects |
|------|-------|---------|
| **Hostile** | -100 to -50 | Refuses interaction, higher prices, negative dialogue |
| **Unfriendly** | -49 to -10 | Curt dialogue, no gifts, standard prices |
| **Neutral** | -9 to 9 | Standard dialogue, gifts accepted, standard prices |
| **Friendly** | 10 to 49 | Warm dialogue, gift bonuses, 5% discount |
| **Trusted** | 50 to 89 | Personal dialogue, unique gifts, 10% discount, special quests |
| **Intimate** | 90 to 100 | Confidant dialogue, best prices (15%), exclusive rewards |

### 8.2 Relationship Changes
| Action | Change | Cooldown |
|--------|--------|----------|
| Complete quest for NPC | +10 to +25 | Once per quest |
| Give loved gift | +8 | Daily |
| Give liked gift | +3 | Daily |
| Give disliked gift | -5 | Daily |
| Give hated gift | -15 | Daily |
| Daily chat (first per day) | +1 | Daily |
| Ignore for 7+ days | -2/day | Passive |
| Fail quest / offend | -10 to -30 | Immediate |

### 8.3 Gift Preference Examples
```gdscript
# Miller Otto (villager_miller_01)
gift_preferences = {
    "loves": ["fine_flour", "wheat_bundle", "mill_repair_kit"],
    "likes": ["bread", "grain", "tools", "ale"],
    "dislikes": ["rotten_food", "weeds"],
    "hates": ["spiders", "fire"]
}

# Ranger Thorne (npc_ranger_01)
gift_preferences = {
    "loves": ["wolf_pelt", "tracking_guide", "dried_meat"],
    "likes": ["herbs", "rope", "arrows", "maps"],
    "dislikes": ["perfume", "heavy_armor"],
    "hates": ["caged_animals", "fire"]
}
```

---

## 9. Dialogue Design

### 9.1 Dialogue Structure per NPC
Each NPC has a dialogue JSON with these standard nodes:
- **greeting** — First interaction, time-aware (morning/afternoon/evening)
- **farewell** — Exit node
- **chat** — General conversation (cycles 3-5 variants)
- **lore** — Region history, rumors, secrets
- **quest_offer** — Conditional on quest availability
- **quest_progress** — During active quest
- **quest_complete** — Turn-in dialogue
- **gift_reaction** — Per preference tier (love/like/dislike/hate)
- **relationship_milestone** — At each tier threshold
- **special_event** — Festival, weather, player achievement

### 9.2 Dialogue Conditions (Examples)
```json
{
  "conditions": {
    "time_of_day": "morning",  // morning, afternoon, evening, night
    "weather": "rainy",  // sunny, rainy, stormy, snowy
    "quest_state": { "find_chicken": "active" },
    "relationship": { "min": 10 },  // Friendly+
    "flag": { "met_mayor": true },
    "inventory_has": { "item_id": "wheat_bundle", "count": 1 },
    "player_level": { "min": 5 }
  }
}
```

### 9.3 Voice Blip Profiles (Easy SFX)
| Profile | Pitch | Speed | Tone | Used By |
|---------|-------|-------|------|---------|
| **elder** | Low | Slow | Warm, gravelly | Elders, mayor, hermit |
| **adult_male** | Mid-Low | Normal | Steady | Most male villagers, guards |
| **adult_female** | Mid-High | Normal | Clear | Most female villagers, merchants |
| **child** | High | Fast | Bright | Children |
| **gruff** | Low | Slow | Rough | Blacksmith, hunter, ranger |
| **cheerful** | High | Fast | Melodic | Bard, innkeeper, children |
| **mysterious** | Mid | Slow | Ethereal | Mystic, hermit, scholar |
| **traveler** | Mid | Normal | Varied | Travelers (randomized per spawn) |

---

## 10. NPC Animation Requirements

### 10.1 Required Animation States (UAL Mapping)
| State | UAL Clip | Loop | Use Case |
|-------|----------|------|----------|
| **Idle** | `Idle` | ✅ | Standing, waiting |
| **Walk** | `Walk` | ✅ | Movement, patrol |
| **Run** | `Sprint` | ✅ | Fleeing, urgent |
| **Sit** | `Sit` / `CrouchIdle` | ✅ | Chairs, ground, campfire |
| **Sleep** | `Sleep` (custom) | ✅ | Bed, night |
| **Eat** | `Eat` (custom) | ✅ | Meals, tavern |
| **Work** | `Work` / `Farm` / `Craft` | ✅ | Forge, mill, farm, shop |
| **Social** | `Talk` / `Gesture` | ❌ | Conversation, plaza |
| **Interact** | `Interact` / `Pickup` | ❌ | Object interaction |
| **Alert** | `Alert` / `LookAround` | ❌ | Guard notice, surprise |

### 10.2 AnimationTree Setup
```
AnimationTree
└── AnimationNodeStateMachinePlayback
    ├── Idle (hub)
    │   ├── Walk (blend by speed)
    │   ├── Run (blend by speed)
    │   ├── Sit
    │   ├── Sleep
    │   ├── Eat
    │   ├── Work
    │   ├── Social (one-shot → Idle)
    │   ├── Interact (one-shot → Idle)
    │   └── Alert (one-shot → Idle)
```

### 10.3 Shared AnimationPlayer (Vuena Blocky)
```gdscript
# Resource: SharedAnimations.tres
# Contains single AnimationPlayer with all 10 clips per archetype
# Instanced by NPCController for Vuena NPCs only
```

---

## 11. NPC Spawning & Management

### 11.1 Region-Based Spawning
Each region scene contains `NPCSpawner` nodes:
```gdscript
# NPCSpawner.gd (attached to Marker3D in region)
@tool
@export var npc_data: NPCData
@export var spawn_on_load: bool = true
@export var spawn_condition: String = ""  # quest flag, time, etc.

func _ready():
    if spawn_on_load and _check_condition(spawn_condition):
        _spawn_npc()

func _spawn_npc():
    var npc_scene = preload("res://scenes/npc/NPCBase.tscn").instantiate()
    var controller = npc_scene.get_node("NPCController")
    controller.npc_data = npc_data
    controller.initialize()
    add_child(npc_scene)
    # Register with NPCManager for schedule updates
    NPCManager.register_npc(npc_data.npc_id, npc_scene)
```

### 11.2 NPC Manager (Autoload)
```gdscript
# NPCManager.gd
extends Node
class_name NPCManager

var active_npcs: Dictionary[String, Node] = {}  # npc_id -> Node

signal npc_spawned(npc_id: String)
signal npc_despawned(npc_id: String)

func register_npc(npc_id: String, npc_node: Node):
    active_npcs[npc_id] = npc_node
    npc_spawned.emit(npc_id)

func unregister_npc(npc_id: String):
    active_npcs.erase(npc_id)
    npc_despawned.emit(npc_id)

func get_npc(npc_id: String) -> Node:
    return active_npcs.get(npc_id)

# Called by TimeManager on hour change
func update_all_schedules(time_str: String):
    for npc in active_npcs.values():
        var controller = npc.get_node("NPCController")
        if controller:
            controller.on_time_changed(time_str)
```

### 11.3 Traveler Spawner (Autoload)
```gdscript
# TravelerSpawner.gd
extends Node
class_name TravelerSpawner

var traveler_pool: Array[NPCData] = []
var active_travelers: Dictionary[String, Node] = {}
var spawn_timer: Timer

func _ready():
    spawn_timer = Timer.new()
    spawn_timer.wait_time = 3600.0  # 1 in-game hour
    spawn_timer.timeout.connect(_check_spawns)
    spawn_timer.autostart = true
    add_child(spawn_timer)
    _load_traveler_pool()

func _check_spawns():
    # Spawn travelers based on region player is in, time, chance
    # Max 2 travelers per region at once
```

---

## 12. Performance Optimization

### 12.1 NPC LOD System
| Distance | Representation | Update Rate |
|----------|----------------|-------------|
| 0-20m | Full Mesh + AnimationTree | Every frame |
| 20-50m | Full Mesh + simplified AnimationTree | Every frame |
| 50-100m | Billboard/Impostor (pre-rendered sprites) | 0.5s |
| 100m+ | Culled (hidden) | N/A |

### 12.2 Schedule Optimization
- **Only active region NPCs** process schedules
- **Distant region NPCs** frozen (TimeManager pauses their schedule)
- **Travelers** only update when in loaded region

### 12.3 Animation Sharing
- **Vuena Blocky:** 1 AnimationPlayer shared across 8+ NPCs
- **Quaternius:** Per-archetype AnimationTree (shared resource), per-NPC AnimationPlayer
- **Animation blending** done in AnimationTree (GPU-friendly)

---

## 13. Content Creation Checklist (Per NPC)

- [ ] NPCData.tres created with all fields
- [ ] Body variant selected (Quaternius base model)
- [ ] Hairstyle assigned (if applicable)
- [ ] Accessories assigned (if applicable)
- [ ] Color overrides set (shirt, pants, skin tone)
- [ ] Schedule written (7+ entries covering 24h)
- [ ] Markers placed in region scene (home, work, social)
- [ ] Dialogue JSON written (all standard nodes + quest nodes)
- [ ] Quest IDs linked (if quest giver)
- [ ] Shop inventory defined (if merchant)
- [ ] Gift preferences defined
- [ ] Relationship base set
- [ ] Voice blip profile assigned
- [ ] LOD distances set
- [ ] Spawn condition defined
- [ ] Tested in region: walks schedule, interacts, dialogues work

---

## 14. Example: Complete NPC Data (Miller Otto)

```gdscript
# res://assets/data/npcs/villager_miller_01.tres
[gd_resource type="NPCData" load_steps=3 format=3 uid://unique_id]

[sub_resource type="ScheduleEntry" id="ScheduleEntry_0"]
time = "05:30"
activity = "walk"
target = "windmill_entrance"
animation = "Walk"
duration_minutes = 5

[sub_resource type="ScheduleEntry" id="ScheduleEntry_1"]
time = "05:35"
activity = "work"
target = "windmill_grindstone"
animation = "Work"
duration_minutes = 360

[sub_resource type="ScheduleEntry" id="ScheduleEntry_2"]
time = "11:30"
activity = "walk"
target = "market_stall_miller"
animation = "Walk"
duration_minutes = 10

[sub_resource type="ScheduleEntry" id="ScheduleEntry_3"]
time = "11:40"
activity = "work"
target = "market_stall_miller"
animation = "Social"
duration_minutes = 180

[sub_resource type="ScheduleEntry" id="ScheduleEntry_4"]
time = "14:40"
activity = "walk"
target = "windmill_entrance"
animation = "Walk"
duration_minutes = 10

[sub_resource type="ScheduleEntry" id="ScheduleEntry_5"]
time = "14:50"
activity = "work"
target = "windmill_grindstone"
animation = "Work"
duration_minutes = 240

[sub_resource type="ScheduleEntry" id="ScheduleEntry_6"]
time = "18:50"
activity = "walk"
target = "home_miller"
animation = "Walk"
duration_minutes = 10

[sub_resource type="ScheduleEntry" id="ScheduleEntry_7"]
time = "19:00"
activity = "eat"
target = "home_miller"
animation = "Eat"
duration_minutes = 60

[sub_resource type="ScheduleEntry" id="ScheduleEntry_8"]
time = "20:00"
activity = "social"
target = "tavern"
animation = "Social"
duration_minutes = 120

[sub_resource type="ScheduleEntry" id="ScheduleEntry_9"]
time = "22:00"
activity = "sleep"
target = "home_miller"
animation = "Sleep"
duration_minutes = 450

[resource]
npc_id = "villager_miller_01"
display_name = "Miller Otto"
archetype = "villager"
biography = "Third-generation miller. Proud of his flour. Worried about the new merchant undercutting prices."
body_variant = "Regular_Male"
hairstyle_mesh = preload("res://assets/characters/npcs/quaternius/hairstyles/Hair_Short_Messy.glb")
color_overrides = {"shirt_color": Color(0.8, 0.6, 0.3), "pants_color": Color(0.3, 0.2, 0.1)}
schedule = [ScheduleEntry_0, ScheduleEntry_1, ScheduleEntry_2, ScheduleEntry_3, ScheduleEntry_4, ScheduleEntry_5, ScheduleEntry_6, ScheduleEntry_7, ScheduleEntry_8, ScheduleEntry_9]
home_marker = "Home_Miller"
work_marker = "Windmill_Grindstone"
social_markers = ["Tavern", "Market_Square"]
dialogue_id = "dialogues/villager_miller_01.json"
quest_ids = ["grain_shortage", "mill_repair"]
relationship_base = 5
gift_preferences = {"loves": ["fine_flour", "wheat_bundle", "mill_repair_kit"], "likes": ["bread", "grain", "tools", "ale"], "dislikes": ["rotten_food", "weeds"], "hates": ["spiders", "fire"]}
voice_profile = "gruff"
lod_distance = 30.0
cull_distance = 100.0
```

---

*NPC Design Document v1.0 — For Antigravity implementation reference.*