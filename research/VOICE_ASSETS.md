# Village Life - Open World: Voice Assets Document

## 1. Voice Strategy Overview

### 1.1 Approach: Procedural Dialogue Blips (No Recorded Voice)
Given the scope (37+ NPCs, extensive dialogue trees, multiple languages planned), **recorded voice acting is not feasible** for this project. Instead, we use **procedural "dialogue blips"** — short, characterful sound bursts that play per dialogue line, conveying tone and speaker identity without words.

**Benefits:**
- Zero localization cost (same blips work for all languages)
- Tiny file size (~50KB total vs 500MB+ for recorded VO)
- Infinite variation (procedural generation)
- Character personality expressed through pitch/timing/timbre
- No recording/editing/QA pipeline needed

### 1.2 Technology: Easy SFX (Godot 4.3+)
- **Source:** https://github.com/Saladin2020/easysfx
- **License:** MIT
- **Integration:** Autoload `SfxBank` + `dialogue_blips.gd` for `DialogueBox`
- **Output:** Deterministic WAV/OGG generated from seed at runtime or pre-baked

---

## 2. Voice Blip Profiles (8 Archetypes)

Each NPC archetype gets a distinct voice profile defined by Easy SFX parameters:

| Profile | Pitch | Speed | Waveform | Character | Used By |
|---------|-------|-------|----------|-----------|---------|
| **elder** | Low (C3) | Slow (0.7x) | Sine + Triangle | Warm, gravelly, wise | Mayor, Grandma Willow, Old Joren, Hermit |
| **adult_male** | Mid-Low (G3) | Normal (1.0x) | Square + Sine | Steady, grounded | Most male villagers, guards, blacksmith, miller |
| **adult_female** | Mid-High (C4) | Normal (1.0x) | Triangle + Sine | Clear, friendly | Most female villagers, merchants, herbalist |
| **child** | High (E5) | Fast (1.3x) | Sine + Noise burst | Bright, energetic | Pip, Lina, village children |
| **gruff** | Low (E3) | Slow (0.8x) | Sawtooth + Square | Rough, weathered | Blacksmith Bran, Hunter Branwen, Ranger Thorne |
| **cheerful** | High (G4) | Fast (1.2x) | Sine + Triangle + Pluck | Melodic, bubbly | Bard Lyra, Innkeeper, Traveler Kael |
| **mysterious** | Mid (C4) | Slow (0.75x) | Sine + Pluck + Partial | Ethereal, enigmatic | Mystic Ora, Scholar Arin, Hermit |
| **traveler** | Variable | Variable | Mixed | Randomized per spawn | All 4 Travelers (unique per game session) |

---

## 3. Easy SFX Configuration

### 3.1 Installation
```bash
# In Godot project root:
git submodule add https://github.com/Saladin2020/easysfx.git addons/easysfx
# Or download ZIP and extract to addons/easysfx/
```

Enable in Project Settings → Plugins → Easy SFX

### 3.2 SfxBank Autoload Setup
```gdscript
# Project Settings → Autoload → SfxBank
# Path: res://addons/easysfx/sfx_bank.gd

# In code:
var sfx_bank = SfxBank  # Global access
sfx_bank.play("voice_elder")  # Play voice blip
```

### 3.3 Voice Preset Definitions (sfxbank.json)
```json
{
  "version": 1,
  "presets": {
    "voice_elder": {
      "type": "voice",
      "voice_id": "elder",
      "params": {
        "pitch": -12,
        "speed": 0.7,
        "waveform": "sine_triangle",
        "partials": 3,
        "pluck": 0.3,
        "variant_seed": 42
      }
    },
    "voice_adult_male": {
      "type": "voice",
      "voice_id": "adult_male",
      "params": {
        "pitch": -5,
        "speed": 1.0,
        "waveform": "square_sine",
        "partials": 2,
        "pluck": 0.1,
        "variant_seed": 101
      }
    },
    "voice_adult_female": {
      "type": "voice",
      "voice_id": "adult_female",
      "params": {
        "pitch": 3,
        "speed": 1.0,
        "waveform": "triangle_sine",
        "partials": 2,
        "pluck": 0.2,
        "variant_seed": 202
      }
    },
    "voice_child": {
      "type": "voice",
      "voice_id": "child",
      "params": {
        "pitch": 16,
        "speed": 1.3,
        "waveform": "sine_noise",
        "partials": 1,
        "pluck": 0.5,
        "variant_seed": 303
      }
    },
    "voice_gruff": {
      "type": "voice",
      "voice_id": "gruff",
      "params": {
        "pitch": -17,
        "speed": 0.8,
        "waveform": "sawtooth_square",
        "partials": 4,
        "pluck": 0.1,
        "variant_seed": 404
      }
    },
    "voice_cheerful": {
      "type": "voice",
      "voice_id": "cheerful",
      "params": {
        "pitch": 7,
        "speed": 1.2,
        "waveform": "sine_triangle_pluck",
        "partials": 3,
        "pluck": 0.6,
        "variant_seed": 505
      }
    },
    "voice_mysterious": {
      "type": "voice",
      "voice_id": "mysterious",
      "params": {
        "pitch": 0,
        "speed": 0.75,
        "waveform": "sine_pluck_partials",
        "partials": 5,
        "pluck": 0.4,
        "variant_seed": 606
      }
    },
    "voice_traveler_base": {
      "type": "voice",
      "voice_id": "traveler",
      "params": {
        "pitch": 0,
        "speed": 1.0,
        "waveform": "mixed",
        "partials": 3,
        "pluck": 0.3,
        "variant_seed": 0
      }
    }
  }
}
```

### 3.4 Traveler Voice Randomization
```gdscript
# In TravelerSpawner.gd when spawning a traveler:
func _generate_traveler_voice(traveler_node: Node):
    var rng = RandomNumberGenerator.new()
    rng.randomize()
    
    var voice_params = {
        "pitch": rng.randi_range(-8, 8),
        "speed": rng.randi_range(80, 120) / 100.0,
        "waveform": rng.randi_range(0, 3),  # 0=sine, 1=square, 2=triangle, 3=mixed
        "partials": rng.randi_range(1, 5),
        "pluck": rng.randi_range(10, 60) / 100.0,
        "variant_seed": rng.randi()
    }
    
    # Create unique voice preset for this traveler instance
    var voice_id = "traveler_%s_%d" % [traveler_node.npc_data.npc_id, Time.get_ticks_msec()]
    SfxBank.add_preset(voice_id, "voice", voice_params)
    
    # Assign to NPC's dialogue component
    traveler_node.get_node("DialogueComponent").voice_preset = voice_id
```

---

## 4. Dialogue Integration

### 4.1 DialogueComponent (on NPC)
```gdscript
# DialogueComponent.gd (attached to NPCBase)
extends Node

@export var voice_preset: String = "voice_adult_male"
@export var blip_per_character: bool = true  # blip per letter vs per word
@export var blip_interval: float = 0.03  # seconds between blips

var current_blip_timer: float = 0.0
var is_speaking: bool = false

func speak_text(text: String) -> void:
    is_speaking = true
    current_blip_timer = 0.0
    
    if blip_per_character:
        _blip_per_character(text)
    else:
        _blip_per_word(text)

func _blip_per_character(text: String):
    for char in text:
        if char != " " and char != "\n":
            SfxBank.play(voice_preset)
            await get_tree().create_timer(blip_interval).timeout
            if not is_speaking:
                break

func _blip_per_word(text: String):
    var words = text.split(" ", false)
    for word in words:
        if word != "":
            SfxBank.play(voice_preset)
            await get_tree().create_timer(blip_interval * word.length()).timeout
            if not is_speaking:
                break

func stop_speaking():
    is_speaking = false
```

### 4.2 DialogueUI Integration
```gdscript
# DialogueUI.gd (autoload or scene)
func show_dialogue(npc_id: String, node_data: Dictionary):
    var npc = NPCManager.get_npc(npc_id)
    var dialogue_comp = npc.get_node("DialogueComponent") if npc else null
    
    var voice_preset = dialogue_comp.voice_preset if dialogue_comp else "voice_adult_male"
    var text = node_data.text
    var speaker = node_data.speaker
    
    # Typewriter effect with voice blips
    var label = $Panel/Label
    label.text = ""
    var char_index = 0
    
    while char_index < text.length():
        label.text += text[char_index]
        char_index += 1
        
        # Play voice blip for non-space chars
        if text[char_index - 1] != " " and text[char_index - 1] != "\n":
            SfxBank.play(voice_preset)
        
        await get_tree().create_timer(0.02).timeout  # typing speed
    
    # Show responses after text complete
    show_responses(node_data.responses)
```

---

## 5. Pre-baked Voice Assets (Alternative)

For platforms where runtime generation is undesirable, pre-bake voice blips:

### 5.1 Generation Script
```gdscript
# generate_voice_assets.gd (run in editor)
@tool
extends EditorScript

func _run():
    var bank = SfxBank.new()
    bank.load_bank("res://addons/easysfx/bank.sfxbank.json")
    
    var profiles = ["voice_elder", "voice_adult_male", "voice_adult_female", 
                    "voice_child", "voice_gruff", "voice_cheerful", "voice_mysterious"]
    
    for preset in profiles:
        for i in range(10):  # 10 variants per profile
            var variant = "%s_var_%02d" % [preset, i]
            var audio = bank.generate_preset(preset, i)  # Uses variant_seed + i
            var path = "res://assets/audio/voice/%s.ogg" % variant
            save_audio(audio, path)
    
    print("Generated %d voice assets" % (profiles.size() * 10))

func save_audio(audio_stream: AudioStreamWAV, path: String):
    var file = FileAccess.open(path, FileAccess.WRITE)
    if file:
        # AudioStreamWAV to OGG conversion would need external tool
        # For now save as WAV
        var wav_path = path.replace(".ogg", ".wav")
        var wav_file = FileAccess.open(wav_path, FileAccess.WRITE)
        if wav_file:
            var data = audio_stream.get_data()
            wav_file.store_buffer(data)
            print("Saved: %s" % wav_path)
```

### 5.2 Pre-baked Asset Structure
```
res://assets/audio/voice/
├── elder/
│   ├── elder_var_00.wav
│   ├── elder_var_01.wav
│   └── ... (10 variants)
├── adult_male/
├── adult_female/
├── child/
├── gruff/
├── cheerful/
├── mysterious/
└── traveler/  (generated at runtime, not pre-baked)
```

### 5.3 Runtime Usage (Pre-baked)
```gdscript
# In DialogueComponent.gd (pre-baked mode)
@export var use_prebaked: bool = true
@export var prebaked_folder: String = "res://assets/audio/voice/"

func speak_text(text: String) -> void:
    if use_prebaked:
        _speak_prebaked(text)
    else:
        _speak_procedural(text)

func _speak_prebaked(text: String):
    var profile = voice_preset.replace("voice_", "")  # "elder", "adult_male", etc.
    var dir = DirAccess.open(prebaked_folder + profile)
    if not dir:
        _speak_procedural(text)
        return
    
    var files = []
    dir.list_dir_begin()
    var file = dir.get_next()
    while file != "":
        if file.ends_with(".wav") or file.ends_with(".ogg"):
            files.append(file)
        file = dir.get_next()
    dir.list_dir_end()
    
    if files.is_empty():
        _speak_procedural(text)
        return
    
    var rng = RandomNumberGenerator.new()
    rng.randomize()
    
    for char in text:
        if char != " " and char != "\n":
            var variant = files[rng.randi_range(0, files.size() - 1)]
            var audio = AudioStreamWAV.load(prebaked_folder + profile + "/" + variant)
            AudioServer.play(audio, 1.0)  # Bus 1 = Voice
            await get_tree().create_timer(0.03).timeout
```

---

## 6. Sound Effects (Non-Voice)

### 6.1 SFX Categories (All CC0)

| Category | Source | Key Assets | Bus |
|----------|--------|------------|-----|
| **Footsteps** | Kenney, SpritePilot, Easy SFX | Grass, dirt, stone, wood, water, gravel | SFX |
| **UI** | Kenney Interface Sounds | Click, hover, confirm, cancel, error, page turn | SFX |
| **Interaction** | SpritePilot, SFXMint | Door open/close, chest, pickup, lever, talk | SFX |
| **Ambience** | Kenney, Freesound (CC0), recorded | Village, forest, mountain, lake, night | Ambience |
| **Weather** | Freesound (CC0), Easy SFX | Rain, wind, thunder, snow | Ambience |
| **Animals** | SpritePilot, Freesound (CC0) | Birds, deer, wolf, chicken, cow | Ambience/SFX |
| **Magic/Special** | Easy SFX, SFXMint | Sparkle, teleport, heal, buff, discover | SFX |
| **Music** | Original (TBD) or CC0 (Kevin MacLeod, etc.) | Region themes, combat, menu | Music |

### 6.2 Footstep System Implementation
```gdscript
# FootstepComponent.gd (on Player and NPCs)
extends Node

@export var footstep_sounds: Dictionary = {
    "grass": ["footstep_grass_01", "footstep_grass_02", "footstep_grass_03"],
    "dirt": ["footstep_dirt_01", "footstep_dirt_02"],
    "stone": ["footstep_stone_01", "footstep_stone_02"],
    "wood": ["footstep_wood_01", "footstep_wood_02"],
    "water": ["footstep_water_01", "footstep_water_02"],
    "gravel": ["footstep_gravel_01", "footstep_gravel_02"],
    "default": ["footstep_dirt_01"]
}

var last_surface: String = "default"
var step_timer: float = 0.0
var step_interval_walk: float = 0.45
var step_interval_run: float = 0.25

func _physics_process(delta):
    if not is_moving():
        return
    
    step_timer += delta
    var interval = is_running() ? step_interval_run : step_interval_walk
    
    if step_timer >= interval:
        play_footstep()
        step_timer = 0.0

func play_footstep():
    var surface = detect_surface()
    var sounds = footstep_sounds.get(surface, footstep_sounds["default"])
    var sound = sounds.pick_random()
    AudioManager.play_sfx(sound, global_position)
    
    # Pitch variation ±10%
    AudioServer.set_bus_effect_instance_parameter(
        AudioServer.get_bus_index("SFX"),
        0,  # PitchShift effect index
        "pitch_scale",
        1.0 + (randf() * 0.2 - 0.1)
    )

func detect_surface() -> String:
    var ray = RayCast3D.new()
    ray.global_position = global_position + Vector3.UP * 0.1
    ray.target_position = global_position + Vector3.DOWN * 1.5
    ray.collision_mask = 1  # Terrain layer
    ray.force_raycast_update()
    
    if ray.is_colliding():
        var collider = ray.get_collider()
        if collider.has_method("get_surface_type"):
            return collider.get_surface_type()
        # Fallback: check texture/material name
        var material = collider.get_material()
        if material:
            return _material_to_surface(material.get_name())
    return last_surface
```

### 6.3 Ambience Zones (Per Region)
```gdscript
# AmbienceZone.gd (Area3D in each region)
extends Area3D

@export var ambience_layers: Array[AmbienceLayer] = []
@export var reverb_preset: String = "default"
@export var fade_time: float = 3.0

var current_players: Array[AudioStreamPlayer3D] = []

func _on_body_entered(body):
    if body.is_in_group("player"):
        _start_ambience()

func _on_body_exited(body):
    if body.is_in_group("player"):
        _stop_ambience()

func _start_ambience():
    for layer in ambience_layers:
        var player = AudioStreamPlayer3D.new()
        player.stream = layer.stream
        player.volume_db = layer.volume_db
        player.pitch_scale = layer.pitch_scale
        player.play()
        current_players.append(player)
        add_child(player)
    
    # Apply reverb
    AudioManager.set_reverb_preset(reverb_preset)

func _stop_ambience():
    for player in current_players:
        player.call_deferred("queue_free")
    current_players.clear()
    AudioManager.set_reverb_preset("default")
```

---

## 7. Audio Bus Configuration

### 7.1 Bus Layout (Project Settings → Audio → Buses)
| Index | Name | Volume | Effects | Purpose |
|-------|------|--------|---------|---------|
| 0 | Master | 0 dB | Limiter, EQ | Final output |
| 1 | Music | -6 dB | Reverb (subtle) | Background music |
| 2 | Ambience | -12 dB | Reverb (zone-based) | Environment loops |
| 3 | SFX | 0 dB | PitchShift (footsteps) | Sound effects |
| 4 | Voice | -3 dB | HighPass (80Hz) | Dialogue blips |

### 7.2 AudioManager Autoload
```gdscript
# AudioManager.gd
extends Node
class_name AudioManager

const BUS_MASTER = 0
const BUS_MUSIC = 1
const BUS_AMBIENCE = 2
const BUS_SFX = 3
const BUS_VOICE = 4

func play_sfx(sound_id: String, position: Vector3 = Vector3.ZERO, volume_db: float = 0.0):
    var stream = SFXLibrary.get(sound_id)
    if stream:
        if position != Vector3.ZERO:
            AudioServer.play(stream, BUS_SFX, volume_db, 1.0, position)
        else:
            AudioServer.play(stream, BUS_SFX, volume_db)

func play_voice_blip(preset: String):
    SfxBank.play(preset)  # Uses Voice bus

func play_music(track_id: String, fade_time: float = 2.0):
    MusicPlayer.play_track(track_id, fade_time)

func set_ambience_zone(layers: Array[AmbienceLayer], reverb: String):
    AmbienceManager.transition_to(layers, reverb)

func set_reverb_preset(preset_name: String):
    var reverb = ReverbPresets.get(preset_name)
    if reverb:
        AudioServer.set_bus_effect(BUS_AMBIENCE, 0, reverb)

func set_master_volume(volume_db: float):
    AudioServer.set_bus_volume_db(BUS_MASTER, volume_db)

func set_bus_volume(bus: int, volume_db: float):
    AudioServer.set_bus_volume_db(bus, volume_db)
```

---

## 8. Asset Inventory (Voice & SFX)

### 8.1 Easy SFX (Procedural)
| Asset | Source | License | Size |
|-------|--------|---------|------|
| easysfx plugin | https://github.com/Saladin2020/easysfx | MIT | ~200KB |
| bank.sfxbank.json | Included | MIT | ~5KB |
| 8 voice presets | Configured in bank | MIT | Runtime gen |

### 8.2 Kenney Audio (Pre-packaged for Godot)
| Pack | AssetLib ID | Files | Format | Bus |
|------|-------------|-------|--------|-----|
| Interface Sounds | 793 | 100 | WAV | SFX |
| UI Audio | 795/796 | 50 | WAV | SFX |
| Voiceover | 247 | ~30 | OGG/WAV | Voice (alt) |
| Digital Audio | 245 | ~50 | OGG | SFX/Music |
| Sci-Fi Sounds | 246 | ~40 | OGG | SFX |

### 8.3 SFXMint (Editor Plugin + Library)
| Asset | Source | License | Integration |
|-------|--------|---------|-------------|
| SFXMint Plugin | https://github.com/sfxmint/sfxmint-godot | MIT | Editor dock |
| Platformer Set | Included | CC0 | 12 sounds |
| Library Access | Online | CC0 | Search/import |

### 8.4 SpritePilot (CC0 Library)
| Asset | Source | License | Files |
|-------|--------|---------|-------|
| 150 SFX Pack | https://spritepilot.com/free-game-assets/sound-effects | CC0 | WAV/OGG/MP3, 10 categories |

### 8.5 Footstep Sources (Specific)
| Surface | Kenney | SpritePilot | Easy SFX | Custom |
|---------|--------|-------------|----------|--------|
| Grass | ✅ | ✅ | Procedural | Record |
| Dirt | ✅ | ✅ | Procedural | Record |
| Stone | ✅ | ✅ | Procedural | Record |
| Wood | ✅ | ✅ | Procedural | Record |
| Water | ✅ | ✅ | Procedural | Record |
| Gravel | ✅ | ✅ | Procedural | Record |

### 8.6 Ambience Sources
| Region | Primary Source | Backup |
|--------|----------------|--------|
| Village | Kenney Digital Audio + SpritePilot ambient | Freesound CC0 |
| Forest | Kenney Digital Audio + SpritePilot ambient | Freesound CC0 |
| Mountain | SpritePilot ambient + Freesound CC0 wind | Record |
| Lake | SpritePilot water + Freesound CC0 | Record |

---

## 9. Localization Considerations

### 9.1 Voice Blips Are Language-Agnostic
- Same blip plays regardless of dialogue text language
- No per-language voice assets needed
- Character identity preserved across translations

### 9.2 Text Timing Adjustment
```gdscript
# In DialogueUI.gd for different languages
var language_timing_multipliers = {
    "en": 1.0,
    "hi": 1.1,   # Hindi slightly longer
    "es": 1.15,  # Spanish longer
    "ja": 0.8,   # Japanese shorter (kanji density)
    "zh": 0.75,  # Chinese shorter
    "ar": 1.2,   # Arabic longer (RTL)
}

func get_typing_speed() -> float:
    var lang = GameManager.current_language
    return 0.02 * language_timing_multipliers.get(lang, 1.0)
```

---

## 10. Implementation Checklist

- [ ] Easy SFX plugin installed and enabled
- [ ] SfxBank autoload configured
- [ ] 8 voice presets defined in bank.sfxbank.json
- [ ] DialogueComponent added to NPCBase scene
- [ ] DialogueUI updated to play voice blips during typewriter
- [ ] Traveler voice randomization implemented
- [ ] Kenney audio packs installed via AssetLib
- [ ] SFXMint plugin installed (optional but recommended)
- [ ] Footstep sounds assigned per surface type
- [ ] FootstepComponent added to Player and NPCBase
- [ ] AmbienceZone scenes created for each region
- [ ] Audio buses configured (Master, Music, Ambience, SFX, Voice)
- [ ] AudioManager autoload implemented
- [ ] Reverb presets defined per region
- [ ] Volume settings menu with per-bus sliders
- [ ] Test: Voice blips play correctly in dialogue
- [ ] Test: Footsteps change per surface
- [ ] Test: Ambience transitions on region enter/exit
- [ ] Test: Music fades on region change
- [ ] Test: Settings persist across sessions

---

## 11. Future: Recorded Voice (Post-Launch)

If budget allows post-launch:
1. **Priority NPCs:** Mayor, Elder, Blacksmith, Ranger, Hermit (5-6 key characters)
2. **Lines:** Greeting, quest offer, quest complete, farewell (~20 lines each)
3. **Process:** Hire voice actors → Record → Edit → Implement as AudioStreamPlayer per line
4. **Fallback:** Keep procedural blips for all other NPCs and dynamic dialogue

---

*Voice Assets Document v1.0 — For Antigravity implementation reference.*