# Village Life - Open World: Technical Plan

## 1. Architecture Overview

### 1.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Godot 4 Engine                         │
├─────────────────────────────────────────────────────────────┤
│  Rendering (Compatibility)  │  Physics  │  Audio  │  Input  │
├─────────────────────────────────────────────────────────────┤
│                     Scene Tree                              │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │  Autoloads  │  │ Current     │  │  Background Loader  │  │
│  │ (Singletons)│  │ Region      │  │  (Threaded)         │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                    Game Systems Layer                       │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────────┐  │
│  │  Player  │ │   NPC    │ │  Quest   │ │   Teleport     │  │
│  │ Controller│ │  System  │ │ Manager  │ │   Manager      │  │
│  └──────────┘ └──────────┘ └──────────┘ └────────────────┘  │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────────┐  │
│  │ Inventory│ │ Dialogue │ │  Time    │ │    Audio       │  │
│  │  System  │ │ Manager  │ │ Manager  │ │   Manager      │  │
│  └──────────┘ └──────────┘ └──────────┘ └────────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                      Data Layer                             │
│  Resources (NPCData, QuestData, TeleportPoint, ItemData)   │
│  Save Files (JSON)  │  Config (ProjectSettings)            │
└─────────────────────────────────────────────────────────────┘
```

### 1.2 Core Design Principles

1. **Scene-per-Region** — Each major area is a separate `.tscn` loaded on demand
2. **Autoload Persistence** — Systems that survive scene changes are Autoloads
3. **Resource-Driven** — Data in `.tres`/`.res` files, not hardcoded
4. **Async First** — All scene/resource loading via `ResourceLoader.load_threaded_request()`
5. **Mobile-First Performance** — Compatibility renderer, LOD, texture budgets, draw call reduction

---

## 2. System Specifications

### 2.1 Player Controller (`PlayerController.gd`)

**Node Structure:**
```
Player (CharacterBody3D)
├── MeshInstance3D (character model)
├── AnimationPlayer (UAL animations)
├── AnimationTree (StateMachine)
├── Camera3D (top-down, spring arm via RemoteTransform3D)
├── CollisionShape3D (Capsule)
├── RayCast3D (ground detection, surface detection)
├── Area3D (interaction range)
└── PlayerController.gd
```

**Key Variables:**
```gdscript
@export var walk_speed: float = 3.5
@export var run_speed: float = 7.0
@export var acceleration: float = 20.0
@export var camera_distance: float = 15.0
@export var camera_angle: float = 50.0  # degrees down
```

**State Machine (AnimationTree):**
```
Idle ↔ Walk ↔ Sprint
  ↓      ↓        ↓
Jump (one-shot, returns to previous)
```

**Input Map Actions:**
- `move` (Vector2) — WASD / Left Stick
- `run` (bool) — Shift / Stick Press
- `interact` (bool) — E / A Button
- `menu` (bool) — Esc / Start
- `inventory` (bool) — Tab / Y
- `map` (bool) — M / Select

**Movement Logic:**
```gdscript
func _physics_process(delta):
    var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
    var target_speed = Input.is_action_pressed("run") ? run_speed : walk_speed
    var target_velocity = input_dir * target_speed
    velocity.x = lerp(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = lerp(velocity.z, target_velocity.z, acceleration * delta)
    move_and_slide()
    
    # Animation blending
    var blend = velocity.length() / run_speed
    animation_tree.set("parameters/Idle/blend_position", 1.0 - blend)
    animation_tree.set("parameters/Walk/blend_position", blend)
    animation_tree.set("parameters/Sprint/blend_position", Input.is_action_pressed("run") ? 1.0 : 0.0)
```

### 2.2 NPC System

#### 2.2.1 NPC Base Scene (`NPCBase.tscn`)
```
NPCBase (CharacterBody3D)
├── MeshInstance3D (body)
├── MeshInstance3D (hairstyle - optional, for Quaternius)
├── AnimationPlayer (shared or per-archetype)
├── AnimationTree (StateMachine)
├── NavigationAgent3D
├── CollisionShape3D (Capsule)
├── Area3D (interaction_trigger)
│   └── CollisionShape3D (Sphere, radius 2.5m)
├── Label3D (nameplate, quest marker)
├── AudioStreamPlayer3D (footsteps, voice blips)
└── NPCController.gd
```

#### 2.2.2 NPCData Resource (`NPCData.tres`)
```gdscript
@tool
class_name NPCData extends Resource

@export var npc_id: String
@export var display_name: String
@export var archetype: String  # villager, guard, merchant, traveler, forest
@export var body_mesh: PackedScene  # Quaternius body variant
@export var hairstyle_mesh: PackedScene  # optional
@export var schedule: Array[ScheduleEntry]
@export var dialogue_id: String  # links to dialogue JSON
@export var quest_ids: Array[String]  # quests this NPC gives
@export var shop_inventory: Array[ItemData]  # if merchant
@export var relationship_base: int = 0  # -100 to 100

class ScheduleEntry:
    var time: String  # "08:00"
    var target_node_path: NodePath  # or marker name
    var activity: String  # "work", "eat", "social", "sleep"
    var animation: String  # "Idle", "Walk", "Sit"
```

#### 2.2.3 NPC Controller (`NPCController.gd`)
```gdscript
extends CharacterBody3D
class_name NPCController

@export var npc_data: NPCData
@export var current_schedule_index: int = 0

var navigation_agent: NavigationAgent3D
var animation_tree: AnimationTree
var state_machine: AnimationNodeStateMachinePlayback
var current_activity: String = "idle"
var target_position: Vector3

func _ready():
    navigation_agent = get_node("NavigationAgent3D")
    animation_tree = get_node("AnimationTree")
    state_machine = animation_tree.get("parameters/playback")
    apply_npc_data()
    TimeManager.schedule_changed.connect(_on_time_changed)
    _on_time_changed(TimeManager.current_time)

func _physics_process(delta):
    if current_activity == "walk" and not navigation_agent.is_navigation_finished():
        var next_pos = navigation_agent.get_next_path_position()
        velocity = (next_pos - global_position).normalized() * walk_speed
        move_and_slide()
        face_direction(velocity)
    else:
        velocity = Vector3.ZERO
        move_and_slide()

func _on_time_changed(time_str: String):
    # Check schedule for new activity
    var new_entry = npc_data.schedule.find(entry -> entry.time == time_str)
    if new_entry:
        set_activity(new_entry.activity, new_entry.target_node_path)

func set_activity(activity: String, target_path: NodePath):
    current_activity = activity
    match activity:
        "walk":
            target_position = get_node(target_path).global_position
            navigation_agent.target_position = target_position
            state_machine.travel("Walk")
        "idle", "work", "social":
            state_machine.travel("Idle")
        "sit":
            state_machine.travel("Sit")
        "sleep":
            state_machine.travel("Sleep")  # or hide NPC
```

#### 2.2.4 Shared AnimationPlayer Optimization (Vuena Blocky NPCs)
```gdscript
# In NPCController.gd for Vuena archetype
@export var use_shared_animations: bool = false

func _ready():
    if use_shared_animations:
        # Load shared AnimationPlayer from resource
        var shared_anim = preload("res://assets/characters/npcs/vuena_blocky/SharedAnimations.tres")
        animation_player = shared_anim.instantiate()
        add_child(animation_player)
    else:
        animation_player = get_node("AnimationPlayer")
```

### 2.3 Quest System

#### 2.3.1 Quest Data Structure (`QuestData.tres`)
```gdscript
@tool
class_name QuestData extends Resource

@export var quest_id: String
@export var title: String
@export var description: String
@export var category: String  # main, side, exploration, activity
@export var steps: Array[QuestStep]
@export var rewards: Dictionary  # {"xp": 100, "items": [], "gold": 50, "unlock_teleport": ""}
@export var prerequisites: Array[String]  # quest_ids
@export var is_repeatable: bool = false
@export var cooldown_hours: int = 0

class QuestStep:
    var step_id: String
    var type: String  # fetch, explore, talk, activity, chain
    var description: String
    var target: String  # item_id, location_id, npc_id, activity_id
    var count: int = 1
    var current_count: int = 0
    var is_complete: bool = false
    var on_complete: Callable  # optional custom logic
```

#### 2.3.2 Quest Manager (`QuestManager.gd` — Autoload)
```gdscript
extends Node
class_name QuestManager

signal quest_started(quest_id: String)
signal quest_updated(quest_id: String, step_id: String)
signal quest_completed(quest_id: String)

@export var quest_database: Dictionary[String, QuestData] = {}
var active_quests: Dictionary[String, QuestInstance] = {}
var completed_quests: Array[String] = []

func start_quest(quest_id: String) -> bool:
    if quest_id in active_quests or quest_id in completed_quests:
        return false
    var quest_data = quest_database[quest_id]
    if not _check_prerequisites(quest_data.prerequisites):
        return false
    active_quests[quest_id] = QuestInstance.new(quest_data)
    quest_started.emit(quest_id)
    save_quests()
    return true

func update_quest_progress(quest_id: String, step_id: String, amount: int = 1):
    if quest_id not in active_quests:
        return
    var instance = active_quests[quest_id]
    var step = instance.data.steps.find(s -> s.step_id == step_id)
    if step and not step.is_complete:
        step.current_count = min(step.current_count + amount, step.count)
        step.is_complete = step.current_count >= step.count
        quest_updated.emit(quest_id, step_id)
        _check_quest_completion(quest_id)

func _check_quest_completion(quest_id: String):
    var instance = active_quests[quest_id]
    if instance.data.steps.all(s -> s.is_complete):
        complete_quest(quest_id)

func complete_quest(quest_id: String):
    var instance = active_quests[quest_id]
    _grant_rewards(instance.data.rewards)
    completed_quests.append(quest_id)
    active_quests.erase(quest_id)
    quest_completed.emit(quest_id)
    save_quests()

func save_quests():
    var data = {
        "active": {k: v.to_dict() for k, v in active_quests},
        "completed": completed_quests
    }
    GameManager.save_json("user://quests.save", data)

func load_quests():
    var data = GameManager.load_json("user://quests.save")
    if data:
        # Restore active quests
        for k, v in data.active:
            var quest_data = quest_database[k]
            active_quests[k] = QuestInstance.from_dict(quest_data, v)
        completed_quests = data.completed
```

### 2.4 Dialogue System

#### 2.4.1 Dialogue JSON Format (`dialogues/villager_01.json`)
```json
{
  "npc_id": "villager_01",
  "nodes": {
    "start": {
      "speaker": "villager_01",
      "text": "Welcome to our village, traveler!",
      "voice_profile": "elder",
      "conditions": {},
      "responses": [
        {"text": "Tell me about the village", "next": "village_info", "conditions": {}},
        {"text": "I'm looking for work", "next": "quest_offer", "conditions": {"quest_state": {"villager_01_quest": "available"}}},
        {"text": "Goodbye", "next": "exit", "conditions": {}}
      ]
    },
    "village_info": {
      "speaker": "villager_01",
      "text": "We're a peaceful farming community. The forest to the east holds ancient ruins.",
      "voice_profile": "elder",
      "responses": [
        {"text": "Interesting...", "next": "start"},
        {"text": "Goodbye", "next": "exit"}
      ]
    },
    "quest_offer": {
      "speaker": "villager_01",
      "text": "We've lost our prized chicken. Find her in the forest?",
      "voice_profile": "elder",
      "responses": [
        {"text": "I'll help!", "next": "quest_accept", "effects": {"start_quest": "find_chicken"}},
        {"text": "Not now", "next": "start"}
      ]
    },
    "quest_accept": {
      "speaker": "villager_01",
      "text": "Thank you! She answers to 'Cluck Norris'.",
      "voice_profile": "elder",
      "responses": [{"text": "On my way", "next": "exit", "effects": {}}]
    },
    "exit": {
      "speaker": "system",
      "text": "",
      "responses": []
    }
  }
}
```

#### 2.4.2 Dialogue Manager (`DialogueManager.gd` — Autoload)
```gdscript
extends Node
class_name DialogueManager

signal dialogue_started(npc_id: String)
signal dialogue_ended()
signal show_response(options: Array[DialogueResponse])

var current_dialogue: Dictionary
var current_node_id: String
var current_npc_id: String

func start_dialogue(npc_id: String, dialogue_id: String):
    current_npc_id = npc_id
    current_dialogue = load("res://dialogues/%s.json" % dialogue_id)
    current_node_id = "start"
    dialogue_started.emit(npc_id)
    _process_node(current_node_id)

func _process_node(node_id: String):
    var node = current_dialogue.nodes[node_id]
    if not node:
        end_dialogue()
        return
    
    # Check conditions
    if not _check_conditions(node.conditions):
        # Find fallback or exit
        _try_fallback(node_id)
        return
    
    # Play voice blip
    if node.voice_profile:
        AudioManager.play_voice_blip(node.voice_profile)
    
    # Show text (via UI signal or direct call)
    DialogueUI.show_text(node.speaker, node.text)
    
    # Build responses
    var valid_responses = []
    for resp in node.responses:
        if _check_conditions(resp.conditions):
            valid_responses.append(resp)
    
    if valid_responses.is_empty():
        _auto_advance(node_id)
    else:
        signal.show_response(valid_responses)

func select_response(response: DialogueResponse):
    _apply_effects(response.effects)
    if response.next:
        current_node_id = response.next
        _process_node(current_node_id)
    else:
        end_dialogue()

func _apply_effects(effects: Dictionary):
    if effects.has("start_quest"):
        QuestManager.start_quest(effects.start_quest)
    if effects.has("give_item"):
        InventoryManager.add_item(effects.give_item.id, effects.give_item.count)
    if effects.has("set_flag"):
        GameManager.set_flag(effects.set_flag.key, effects.set_flag.value)
    if effects.has("change_relationship"):
        RelationshipManager.change(current_npc_id, effects.change_relationship.amount)
```

### 2.5 Teleportation System

#### 2.5.1 Teleport Point Resource (`TeleportPoint.tres`)
```gdscript
@tool
class_name TeleportPoint extends Resource

@export var point_id: String
@export var display_name: String
@export var region_name: String
@export var scene_path: String  # e.g., "res://scenes/world/village_center.tscn"
@export var spawn_position: Vector3
@export var camera_position: Vector3
@export var unlock_condition: String  # quest_id, flag, or "always"
@export var is_unlocked: bool = false
@export var icon_texture: Texture2D
```

#### 2.5.2 Teleport Manager (`TeleportManager.gd` — Autoload)
```gdscript
extends Node
class_name TeleportManager

signal teleport_started(target_point_id: String)
signal teleport_progress(progress: float)
signal teleport_completed(point_id: String)

@export var teleport_points: Dictionary[String, TeleportPoint] = {}
var current_region: String = ""
var current_region_scene: Node = null
var loading_screen: Control

func _ready():
    loading_screen = preload("res://ui/LoadingScreen.tscn").instantiate()
    get_tree().root.add_child(loading_screen)
    loading_screen.hide()
    _check_all_unlocks()

func request_teleport(point_id: String):
    var point = teleport_points[point_id]
    if not point or not point.is_unlocked:
        return
    
    teleport_started.emit(point_id)
    _load_region_async(point)

func _load_region_async(point: TeleportPoint):
    loading_screen.show()
    loading_screen.set_progress(0.0)
    
    # Unload current region
    if current_region_scene:
        current_region_scene.queue_free()
        current_region_scene = null
    
    # Request async load
    ResourceLoader.load_threaded_request(point.scene_path, "PackedScene")
    
    # Poll for progress
    await _wait_for_load(point)

func _wait_for_load(point: TeleportPoint) -> void:
    while true:
        var status = ResourceLoader.load_threaded_get_status(point.scene_path)
        match status:
            ResourceLoader.THREADED_LOAD_STATUS_IN_PROGRESS:
                var progress = ResourceLoader.load_threaded_get_progress(point.scene_path)
                loading_screen.set_progress(progress)
                await get_tree().process_frame
            ResourceLoader.THREADED_LOAD_STATUS_LOADED:
                _on_region_loaded(point)
                break
            ResourceLoader.THREADED_LOAD_STATUS_FAILED:
                push_error("Failed to load region: %s" % point.scene_path)
                loading_screen.hide()
                break
            _:
                await get_tree().process_frame

func _on_region_loaded(point: TeleportPoint):
    var packed_scene = ResourceLoader.load_threaded_get(point.scene_path)
    current_region_scene = packed_scene.instantiate()
    get_tree().root.add_child(current_region_scene)
    
    # Position player
    var player = GameManager.get_player()
    if player:
        player.global_position = point.spawn_position
        player.camera_global_position = point.camera_position
    
    current_region = point.region_name
    GameManager.auto_save()  # Save on region change
    
    loading_screen.hide()
    teleport_completed.emit(point.point_id)

func _check_all_unlocks():
    for point in teleport_points.values():
        point.is_unlocked = _evaluate_condition(point.unlock_condition)
    # Auto-unlock starting point
    teleport_points["village_square"].is_unlocked = true

func unlock_point(point_id: String):
    if point_id in teleport_points:
        teleport_points[point_id].is_unlocked = true
        # Update UI if map open
        MapUI.refresh_points()
```

### 2.6 Inventory System

#### 2.6.1 Item Data (`ItemData.tres`)
```gdscript
@tool
class_name ItemData extends Resource

@export var item_id: String
@export var display_name: String
@export var description: String
@export var category: String  # tool, consumable, quest, collectible, material
@export var icon: Texture2D
@export var max_stack: int = 99
@export var is_quest_item: bool = false
@export var use_effect: Dictionary  # {"health": 20}, {"teleport": "point_id"}
@export var sell_price: int = 0
@export var buy_price: int = 0
```

#### 2.6.2 Inventory Manager (`InventoryManager.gd` — Autoload)
```gdscript
extends Node
class_name InventoryManager

signal inventory_changed()
signal item_added(item_id: String, count: int)
signal item_removed(item_id: String, count: int)

var slots: Array[InventorySlot] = []  # Fixed size (e.g., 30)
var max_slots: int = 30

func add_item(item_id: String, count: int = 1) -> bool:
    var item_data = ItemDatabase.get(item_id)
    if not item_data:
        return false
    
    # Try stack first
    for slot in slots:
        if slot.item_id == item_id and slot.count < item_data.max_stack:
            var addable = min(count, item_data.max_stack - slot.count)
            slot.count += addable
            count -= addable
            if count <= 0:
                inventory_changed.emit()
                item_added.emit(item_id, addable)
                return true
    
    # New slot
    for i in range(max_slots):
        if slots[i].is_empty():
            slots[i] = InventorySlot.new(item_id, count)
            inventory_changed.emit()
            item_added.emit(item_id, count)
            return true
    
    return false  # Full

func remove_item(item_id: String, count: int = 1) -> bool:
    for slot in slots:
        if slot.item_id == item_id:
            if slot.count >= count:
                slot.count -= count
                if slot.count <= 0:
                    slot.clear()
                inventory_changed.emit()
                item_removed.emit(item_id, count)
                return true
    return false

func has_item(item_id: String, count: int = 1) -> bool:
    var total = 0
    for slot in slots:
        if slot.item_id == item_id:
            total += slot.count
            if total >= count:
                return true
    return false
```

### 2.7 Save System

#### 2.7.1 Game Manager (`GameManager.gd` — Autoload)
```gdscript
extends Node
class_name GameManager

var player: Node = null
var current_save_slot: int = 1
const SAVE_VERSION = 1

func _ready():
    # Register as global access point
    Engine.register_singleton("GameManager", self)

func get_player() -> Node:
    return player

func register_player(player_node: Node):
    player = player_node

func save_game(slot: int = 1) -> bool:
    var save_data = {
        "version": SAVE_VERSION,
        "timestamp": Time.get_unix_time_from_datetime(Time.get_datetime_now()),
        "player": _serialize_player(),
        "quests": QuestManager.get_save_data(),
        "inventory": InventoryManager.get_save_data(),
        "relationships": RelationshipManager.get_save_data(),
        "flags": _get_all_flags(),
        "teleports": TeleportManager.get_save_data(),
        "time": TimeManager.get_save_data(),
        "position": _get_player_position(),
        "region": TeleportManager.current_region
    }
    
    var file_path = "user://save_slot_%d.save" % slot
    return save_json(file_path, save_data)

func load_game(slot: int = 1) -> bool:
    var file_path = "user://save_slot_%d.save" % slot
    var data = load_json(file_path)
    if not data:
        return false
    
    if data.version != SAVE_VERSION:
        push_warning("Save version mismatch, attempting migration")
        data = _migrate_save(data)
    
    # Restore in order
    TeleportManager.load_save_data(data.teleports)
    TimeManager.load_save_data(data.time)
    QuestManager.load_save_data(data.quests)
    InventoryManager.load_save_data(data.inventory)
    RelationshipManager.load_save_data(data.relationships)
    _set_all_flags(data.flags)
    
    # Teleport to saved region
    if data.region:
        TeleportManager.request_teleport_by_region(data.region, data.position)
    
    current_save_slot = slot
    return true

func auto_save():
    save_game(current_save_slot)

func save_json(path: String, data: Variant) -> bool:
    var file = FileAccess.open(path, FileAccess.WRITE)
    if not file:
        return false
    file.store_string(JSON.stringify(data, "\t"))
    return true

func load_json(path: String) -> Variant:
    var file = FileAccess.open(path, FileAccess.READ)
    if not file:
        return null
    var text = file.get_as_text()
    var result = JSON.parse_string(text)
    return result.data if result.error == OK else null
```

---

## 3. Scene Structure Standards

### 3.1 Region Scene Template (`region_template.tscn`)
```
Region_[Name] (Node3D)
├── Meta (Node)
│   ├── RegionName: String
│   ├── RegionID: String
│   ├── Bounds: AABB (for camera clamping)
│   └── DefaultSpawnPoint: Marker3D
├── Environment (WorldEnvironment)
│   ├── Sky (PhysicalSkyMaterial or HDRI)
│   ├── LightmapGI (baked)
│   ├── VolumetricFog (optional, disabled on mobile)
│   └── Adjustment (Tonemap, Exposure)
├── Lighting (Node3D)
│   ├── DirectionalLight3D (Sun, time-of-day driven)
│   └── ReflectionProbe (for interiors)
├── Navigation (NavigationRegion3D)
│   └── NavigationMesh (baked, source geometry = Terrain + Buildings)
├── Terrain (StaticBody3D)
│   ├── CollisionShape3D (Trimesh or HeightMap)
│   └── MeshInstance3D (terrain mesh + materials)
├── Buildings (Node3D) — instanced from library
├── Props (Node3D) — instanced from library
├── NPCs (Node3D)
│   ├── NPC_[Name] (NPCBase instance + NPCData)
│   └── ...
├── TeleportPoints (Node3D)
│   ├── TP_[Name] (Area3D + TeleportPoint resource)
│   └── ...
├── QuestTriggers (Node3D)
│   ├── Trigger_[Name] (Area3D + script)
│   └── ...
├── AmbienceZones (Node3D)
│   ├── Zone_[Name] (AudioStreamPlayer3D + Area3D for reverb)
│   └── ...
└── SpawnPoints (Node3D)
    ├── SP_Default (Marker3D)
    └── SP_[TeleportID] (Marker3D)
```

### 3.2 Naming Conventions
- **Scenes:** `PascalCase.tscn` (e.g., `VillageCenter.tscn`, `PlayerController.tscn`)
- **Scripts:** `snake_case.gd` (e.g., `player_controller.gd`, `npc_controller.gd`)
- **Resources:** `PascalCase.tres` (e.g., `NPCData.tres`, `QuestData.tres`)
- **Autoloads:** `PascalCase` class_name (e.g., `GameManager`, `QuestManager`)
- **Signals:** `snake_case` (e.g., `quest_completed`, `teleport_started`)
- **Export variables:** `snake_case` with `@export` (e.g., `@export var walk_speed`)

### 3.3 Asset Organization
```
res://assets/
├── characters/
│   ├── player/
│   │   ├── model.glb
│   │   ├── textures/
│   │   └── animations/
│   └── npcs/
│       ├── quaternius/
│       ├── kaykit/
│       └── vuena/
├── environment/
│   ├── village/
│   ├── forest/
│   ├── mountain/
│   └── lake/
├── materials/  (auto-generated .tres from Assets2Godot)
├── audio/
│   ├── sfx/
│   ├── music/
│   └── voice/
└── ui/
    ├── icons/
    └── fonts/
```

---

## 4. Performance Budget (Target Hardware)

### 4.1 Frame Budget (30 FPS = 33.3ms/frame)

| System | Budget (ms) | Notes |
|--------|-------------|-------|
| **Rendering** | 16-20ms | Compatibility renderer, 720p target |
| **Physics** | 3-5ms | 60 Hz tick, simple collisions |
| **Scripts** | 2-4ms | GDScript, avoid heavy _process |
| **Animation** | 2-3ms | AnimationTree blending |
| **Audio** | 1-2ms | Bus mixing, streaming |
| **UI** | 1-2ms | CanvasItems, minimal updates |
| **Total** | **25-36ms** | Target ≤33ms, optimize to fit |

### 4.2 Rendering Budgets

| Metric | Target | Mobile Limit |
|--------|--------|--------------|
| **Draw Calls** | < 100 | < 50 ideal |
| **Triangles/Frame** | < 500k | < 300k |
| **Texture Memory** | < 256MB | < 128MB |
| **Shadow Map** | 1024² | 512² (Low preset) |
| **Lights Affecting Mesh** | ≤ 4 | ≤ 2 |
| **Transparent Objects** | Minimal | Avoid |

### 4.3 Optimization Techniques

#### Mesh Instancing (Critical for Nature)
```gdscript
# Instead of 500 individual Tree MeshInstance3D:
var multi_mesh = MultiMesh.new()
multi_mesh.mesh = tree_mesh
multi_mesh.instance_count = 500
multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
multi_mesh.color_format = MultiMesh.COLOR_NONE

for i in 500:
    var x = randf_range(-50, 50)
    var z = randf_range(-50, 50)
    var y = get_terrain_height(x, z)
    multi_mesh.set_instance_transform(i, Transform3D(Basis(), Vector3(x, y, z)))

var multi_mesh_instance = MultiMeshInstance3D.new()
multi_mesh_instance.multimesh = multi_mesh
add_child(multi_mesh_instance)
# Result: 1 draw call for 500 trees
```

#### LOD System (Godot 4.3+)
```gdscript
# On MeshInstance3D or MultiMeshInstance3D:
lod_threshold_1 = 15.0   # High detail
lod_threshold_2 = 40.0   # Medium
lod_threshold_3 = 100.0  # Low (billboard)
# Assign different meshes per LOD level
```

#### Texture Import Settings (Mobile)
```ini
# Project Settings → Rendering → Textures
vram_texture_compression/import_for_3d = true
vram_texture_compression/compress_standard = "ETC2"  # Android default
# Per-texture override in Import dock:
# - Albedo: VRAM Compressed (ETC2/ASTC)
# - Normal: VRAM Compressed (ETC2/ASTC)
# - Roughness/AO/Height: VRAM Compressed (if needed)
# - UI/Pixel Art: Lossless (no compression)
```

#### Shader Simplification
- Use `StandardMaterial3D` with minimal features
- Disable: `refraction`, `subsurface_scattering`, `anisotropy`, `clearcoat`
- Enable: `vertex_lighting` for distant objects (forces vertex shader lighting)
- Mobile: `rendering/quality/shaders/force_vertex_shading = true` (Low preset)

---

## 5. Android-Specific Configuration

### 5.1 Export Presets (Project → Export)

**Android Preset:**
```ini
# Rendering
rendering_method = "compatibility"
gles3_minimum_version = "3.0"  # OpenGL ES 3.0

# Application
package_name = "com.yourstudio.villagelife"
version_code = 1
version_name = "1.0.0"
orientation = "landscape"
permissions = ["INTERNET", "ACCESS_NETWORK_STATE", "WAKE_LOCK"]

# Icons & Splash
adaptive_icon_foreground = "res://assets/ui/icons/icon_foreground.png"
adaptive_icon_background = "res://assets/ui/icons/icon_background.png"
splash_image = "res://assets/ui/splash.png"

# Keystore (Debug)
debug_keystore = "debug.keystore"
debug_keystore_pass = "android"
debug_key_alias = "androiddebugkey"
debug_key_pass = "android"
```

### 5.2 Gradle Build (Godot 4.6+)
- Enable "Custom Build" in Android export → Gradle
- Use `build.gradle` customization for ProGuard/R8:
```gradle
android {
    buildTypes {
        release {
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

### 5.3 Android Manifest Additions
```xml
<!-- In Android export → Custom Manifest -->
<application android:hardwareAccelerated="true"
             android:largeHeap="true">
    <meta-data android:name="com.google.android.gms.games.APP_ID"
               android:value="@string/game_services_id" />
</application>
```

### 5.4 Performance Testing Checklist
- [ ] Test on Android 7.0+ (Compatibility renderer minimum)
- [ ] Profile with `adb shell dumpsys gfxinfo <package>`
- [ ] Monitor GPU/CPU with Godot Profiler (Tracy/Perfetto)
- [ ] Test Low/Medium/High graphics presets
- [ ] Verify background loading doesn't crash (thread safety)
- [ ] Test save/load on app pause/resume
- [ ] Check audio focus handling (phone calls, notifications)

---

## 6. Development Workflow

### 6.1 Git Strategy
```
main → Protected, release tags only
develop → Integration branch
feature/* → Feature branches (player, npc, quest, teleport, world)
hotfix/* → Urgent fixes
```

### 6.2 Code Review Checklist
- [ ] No blocking loads in `_ready`/`_process` (use threaded loading)
- [ ] Autoloads don't reference scene-specific nodes directly
- [ ] Resources used for data, not hardcoded dictionaries
- [ ] Signals for cross-system communication (no direct calls)
- [ ] Mobile-tested: draw calls, texture memory, frame time
- [ ] Save/load tested for new data types
- [ ] License headers on new asset imports

### 6.3 Testing Protocol
1. **Unit:** Individual systems (QuestManager, InventoryManager) via GDScript tests
2. **Integration:** Scene transitions, save/load, teleport flow
3. **Performance:** Automated frame time capture on target device
4. **Playtest:** Weekly 30-min sessions, document issues

---

## 7. Handoff Checklist for Antigravity

### 7.1 Assets Delivered
- [ ] All assets in `res://assets/` per folder structure
- [ ] License files in `res://assets/licenses/`
- [ ] Import verified (no errors in Output log)
- [ ] LOD meshes generated for trees/props
- [ ] NavigationMeshes baked for all regions
- [ ] LightmapGI baked for static scenes

### 7.2 Systems Implemented
- [ ] PlayerController (move, run, camera, interact)
- [ ] NPCBase + NPCController + Schedule system
- [ ] QuestManager + QuestData resources
- [ ] DialogueManager + JSON dialogue files
- [ ] TeleportManager + TeleportPoint resources + LoadingScreen
- [ ] InventoryManager + ItemData resources
- [ ] GameManager (save/load, auto-save, flags)
- [ ] AudioManager (buses, ambience, SFX, voice blips)
- [ ] TimeManager (in-game time, schedule triggers)
- [ ] RelationshipManager (NPC affinity)

### 7.3 Scenes Built
- [ ] VillageCenter.tscn (full, with NPCs, teleports, quests)
- [ ] VillageOutskirts.tscn
- [ ] ForestEast.tscn
- [ ] ForestWest.tscn
- [ ] MountainPath.tscn
- [ ] LakeDistrict.tscn
- [ ] MainMenu.tscn
- [ ] LoadingScreen.tscn
- [ ] UI scenes (HUD, Inventory, QuestLog, Map, Dialogue, Settings)

### 7.4 Documentation
- [ ] This TECHNICAL_PLAN.md
- [ ] RESEARCH_REPORT.md
- [ ] ASSET_INVENTORY.md
- [ ] GAME_DESIGN_DOCUMENT.md
- [ ] NPC_DESIGN.md
- [ ] VOICE_ASSETS.md
- [ ] HANDOFF.md
- [ ] TASKS.md

### 7.5 Android Build Verified
- [ ] Debug APK builds and runs
- [ ] Release APK builds (signed)
- [ ] Graphics settings menu functional
- [ ] Save/load works across app restarts
- [ ] Teleport loading screen shows progress
- [ ] No crashes on region transitions

---

## 8. Future Extensibility

### 8.1 Modular Systems Ready for Expansion
- **Crafting:** Add `CraftingManager`, `RecipeData` resources
- **Farming:** Add `FarmPlot` nodes, `CropData`, growth timeline
- **Combat:** Add `CombatManager`, `WeaponData`, `EnemyData`
- **Multiplayer:** Autoloads designed for single-player; NetworkManager would wrap state
- **Procedural:** Region scenes can be generated at runtime using same asset library

### 8.2 Data-Driven Content Pipeline
All content (quests, NPCs, items, teleports) in `.tres`/`.json` → enables:
- Designer-friendly editing (Godot Inspector)
- Localization (external JSON)
- Mod support (override resources)
- Live updates (download new content packs)

---

*Technical Plan v1.0 — Implementation reference for Antigravity.*