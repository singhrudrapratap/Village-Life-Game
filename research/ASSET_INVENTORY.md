# Village Life - Open World: Asset Inventory

## Overview
Verified free (CC0) 3D assets organized by category with import instructions, licensing, and Godot 4 compatibility notes.

---

## 1. Player Character Assets

### 1.1 Primary Recommendation: Quaternius Universal Base Characters

| Property | Value |
|----------|-------|
| **Source** | https://quaternius.itch.io/universal-base-characters |
| **Download** | `Universal Base Characters[Standard].zip` (122 MB) |
| **License** | CC0 1.0 Universal |
| **Attribution** | None required |
| **Format** | GLB, FBX, OBJ, BLEND |
| **Models** | 6 base characters (Superhero/Regular/Teen × Male/Female) |
| **Hairstyles** | 20 mix-and-match |
| **Rig** | Humanoid, animation-friendly topology, retargetable |
| **Triangles** | ~15,000–25,000 per character |
| **Godot 4 Import** | Native GLB; Source version includes Godot project with custom shaders |
| **Animation Compatibility** | Universal Animation Library (UAL) |
| **Recommended Variant** | `Regular_Male_FullBody.gltf` + `Regular_Male_Texture.png` for realistic male player |

**Import Instructions:**
1. Download Standard zip from itch.io
2. Extract `Godot - UE/` folder (contains GLB format)
3. Copy `Regular_Male_FullBody.glb` + texture to `res://assets/characters/player/`
4. In Godot: FileSystem dock → double-click GLB → Import tab → ensure "Animation" import enabled
5. Create `CharacterBody3D` scene, add `AnimationPlayer`, link imported animations

### 1.2 Backup: KayKit Adventurers

| Property | Value |
|----------|-------|
| **Source** | https://kaylousberg.itch.io/kaykit-adventurers |
| **Download** | Free tier (5 characters + 25 accessories) |
| **License** | CC0 1.0 Universal |
| **Format** | GLB, FBX |
| **Rig** | Rigged, compatible with KayKit Character Animations |
| **Triangles** | ~3,000–5,000 (mobile optimized) |
| **Godot 4 Import** | Native GLB |

### 1.3 Low-Poly Shared Rig: Vuena Blocky Characters

| Property | Value |
|----------|-------|
| **Source** | https://github.com/Vuena/free-low-poly-characters-cc0 |
| **Download** | Repository `GLB/` folder (8 characters) |
| **License** | CC0 1.0 Universal |
| **Format** | GLB, FBX |
| **Rig** | Shared 22-bone Mixamo-compatible skeleton |
| **Animations** | 10 per character (idle, walk, run, jump, fall, wave, cheer, dance, punch, death) |
| **Triangles** | 2,466–4,628 each |
| **Godot 4 Import** | Native GLB; includes Godot 4 sample project in `Godot/` |
| **Optimization** | Single AnimationPlayer for all NPCs (shared skeleton) |

---

## 2. Animation Assets

### 2.1 Primary: Quaternius Universal Animation Library (UAL)

| Property | Value |
|----------|-------|
| **Source** | https://quaternius.itch.io/universal-animation-library |
| **Download** | `Universal Animation Library[Standard].zip` |
| **License** | CC0 1.0 Universal |
| **Format** | GLB (in `Unreal-Godot/` folder), FBX |
| **Animations** | 45 clips: walk, jog, sprint, jump, swim, sit, crouch, sword, pistol, spells, punches, dance, roll, etc. |
| **Rig** | Universal humanoid (matches Universal Base Characters) |
| **Godot 4 Import** | Native GLB; Source version includes Godot project with AnimationPlayer setup |
| **Retargeting** | Compatible with Mixamo rig via bone-name mapping |

**Key Animations for Top-Down Movement:**
- `Walk` — 1.3s loop
- `Jog` — 0.9s loop
- `Sprint` — 0.7s loop
- `Idle` — breathing idle
- `Jump` — single play
- `CrouchIdle` / `CrouchWalk` — stealth

**Import Instructions:**
1. Download Standard zip
2. Extract `Unreal-Godot/UAL1_Standard.glb`
3. Copy to `res://assets/animations/ual/`
3. In Godot: Import → Animation tab → set Loop Mode for walk/jog/sprint/idle
4. Use `AnimationTree` with `AnimationNodeStateMachinePlayback` for blending

### 2.2 Supplemental: Cinevva / 3D Valley (Browser Retargeting)

| Property | Value |
|----------|-------|
| **Source** | https://app.cinevva.com/tools/animations or https://3dvalley.com/3d-animations |
| **License** | CC0 1.0 (from Quaternius UAL) |
| **Format** | GLB (retargeted in browser) |
| **Animations** | 260 motions + 99 poses (Cinevva) / 79 clips (3D Valley) |
| **Workflow** | Upload your rigged GLB → retarget in browser → download animated GLB |
| **Use Case** | Quick retargeting to custom rigs without Blender |

---

## 3. Village Buildings & Props

### 3.1 Primary: Quaternius Medieval Village MegaKit

| Property | Value |
|----------|-------|
| **Source** | https://quaternius.itch.io/medieval-village-megakit |
| **Download** | `Medieval Village MegaKit[Standard].zip` (153 MB) |
| **License** | CC0 1.0 Universal |
| **Format** | GLB, FBX, OBJ |
| **Models** | 300+ modular pieces (walls, floors, stairs, roofs, doors, windows, props) |
| **Style** | Medieval low-poly, grid-based modular system |
| **Textures** | Atlas-textured (single texture per category) |
| **Godot 4 Import** | Source version includes full Godot project with custom shaders (wear colors) |
| **Key Categories** | Houses, shops, market stalls, roads, walls, fences, wells, signs, props |

**Import Instructions:**
1. Download Standard or Source version
2. Source version: open `Godot/` folder as Godot project → all assets pre-imported with shaders
3. Standard version: copy `glTF/` folder to `res://assets/environment/village/`
4. Use `GridMap` or manual placement for modular construction
5. Atlas textures: import as `StandardMaterial3D` with `albedo_texture` + `normal_map`

### 3.2 Supplemental: Kenney Building Kit

| Property | Value |
|----------|-------|
| **Source** | https://kenney.nl/assets/building-kit or https://opengameart.org/content/building-kit |
| **Download** | `kenney_building-kit.zip` (1.6 MB) |
| **License** | CC0 1.0 Universal |
| **Format** | OBJ, FBX, GLTF |
| **Models** | ~80 (walls, windows, doors animated, roofs) |
| **Use Case** | Additional modular pieces, animated doors |

### 3.3 Individual Houses (Mint)

| Asset | Source | Triangles | Style |
|-------|--------|-----------|-------|
| Low Poly Village House | https://mint.gg/free-3d-models/low-poly-village-house | 19,802 | Low-poly shelter |
| Pakistani Village House | https://mint.gg/free-3d-models/pakistani-village-house | 19,790 | Realistic mud-brick |
| Village House | https://mint.gg/free-3d-models/village-house | 19,150 | Realistic rural |
| Low Poly Cottage | https://mint.gg/free-3d-models/low-poly-cottage | 19,180 | Stylized cottage |

All: CC0, GLB, native Godot import.

---

## 4. Forest & Nature Assets

### 4.1 Primary: KayKit Forest Nature Pack

| Property | Value |
|----------|-------|
| **Source** | https://kaylousberg.itch.io/kaykit-forest |
| **Download** | Free tier (100+ models) |
| **License** | CC0 1.0 Universal |
| **Format** | GLB, FBX, OBJ |
| **Models** | 200+ unique (1500+ with recolors): trees, bushes, rocks, grass, terrain |
| **Style** | Stylized low-poly |
| **Godot 4 Import** | Native GLB |

### 4.2 Primary: Amir Forest Nature Pack

| Property | Value |
|----------|-------|
| **Source** | https://ahmedamirdev.itch.io/amir-forest-nature-pack |
| **Download** | `FREE.rar` (14 MB) |
| **License** | CC0 1.0 Universal |
| **Format** | GLB, FBX, BLEND |
| **Models** | 200+ organized by biome (Forest, Desert, Arctic, Fantasy, Farm) |
| **Content** | Oak, Pine, Palm, Willow, Birch, Cactus, Dead trees, Bonsai, Snowy trees, Rocks, Cliffs, Hills |
| **Godot 4 Import** | Native GLB; biome-organized folders |

### 4.3 Supplemental: Quaternius Stylized Nature MegaKit

| Property | Value |
|----------|-------|
| **Source** | https://quaternius.itch.io/stylized-nature-megakit |
| **License** | CC0 1.0 Universal |
| **Models** | 116 unique (40 trees, 35 plants/flowers, 27 rocks, grass, bushes) |
| **Godot 4** | Shaders included in Source version |

### 4.4 Tree Packs (Polyy.AI)

| Pack | Source | Models | Format |
|------|--------|--------|--------|
| Coniferous Trees | https://polyyai.itch.io/3d-coniferous-trees-pack | 65 (pines, firs, spruces, cedars...) | GLB |
| Deciduous Trees | https://polyyai.itch.io/3d-deciduous-trees-pack | 14 (oak, birch, blossom, autumn) | GLB |

---

## 5. Mountain & Lake Assets

### 5.1 Mountain/Hill Props: Gobkit Nature Kit

| Property | Value |
|----------|-------|
| **Source** | https://gobkit.itch.io/gobkit-free-low-poly-nature-kit-41-cc0-environment-assets-glb |
| **License** | CC0 1.0 Universal |
| **Format** | GLB (41 separate centered props) |
| **Models** | Mountains (3), Far mountains (3), Hills (3), Sand hills (3), Cliffs, Rocks, Grass, Reeds, Clouds |
| **Godot 4 Import** | Drag-drop GLBs into `res://assets/environment/mountain/` |

### 5.2 Lake System: Lake Plane (Tileable)

| Property | Value |
|----------|-------|
| **Source** | https://grab3d.com/models/nature/lake-plane/ |
| **License** | CC0 1.0 Universal |
| **Format** | GLB, FBX, BLEND, USDZ, OBJ |
| **Description** | 4×4m modular lake tile with water, lily pads, shore rim (gravel, stones, cattails) |
| **Chaining** | Tiles connect seamlessly for lakes of any size |
| **Shore Height** | 0.3m rise to grass verge (matches terrain kits) |
| **Godot 4 Import** | Native GLB; duplicate/rotate for lake shape |

### 5.3 Sky Lighting: HDRIs

| Source | License | Use |
|--------|---------|-----|
| Poly Haven | CC0 | Mountain, alpine, overcast, sunset HDRIs for WorldEnvironment |
| ambientCG | CC0 | Outdoor HDRIs, 16-bit EXR/HDR |

---

## 6. NPC Character Assets

### 6.1 Customizable NPCs: Quaternius Universal Base Characters

| Property | Value |
|----------|-------|
| **Source** | Same as player (https://quaternius.itch.io/universal-base-characters) |
| **Variants** | 6 base models × 20 hairstyles = 120+ unique NPCs |
| **Workflow** | Swap hairstyle meshes at runtime; retarget UAL animations |
| **Godot Implementation** | Single `CharacterBody3D` scene + `AnimationTree`; hairstyle as child `MeshInstance3D` |

### 6.2 Pre-Animated NPCs: Quaternius Animated Packs

| Pack | Source | Content |
|------|--------|---------|
| Animated Men | https://quaternius.com/packs/animatedmen.html | Pre-animated male patrons |
| Animated Women | https://quaternius.com/packs/animatedwomen.html | Pre-animated female patrons |
| Ultimate Animated Character | https://quaternius.com/packs/ultimatedanimatedcharacter.html | One-click walk/idle set |

All CC0, GLB/FBX/OBJ/BLEND.

### 6.3 Stylized Variety: KayKit Adventurers

| Property | Value |
|----------|-------|
| **Source** | https://kaylousberg.itch.io/kaykit-adventurers |
| **Characters** | 5 base + 3 extra, 25+ accessories (hats, weapons, backpacks) |
| **Animations** | 133 humanoid animations (separate pack) |
| **Use Case** | Quest givers, shopkeepers, unique NPCs |

### 6.4 Shared-Skeleton Optimization: Vuena Blocky Characters

| Property | Value |
|----------|-------|
| **Source** | https://github.com/Vuena/free-low-poly-characters-cc0 |
| **Characters** | 8 archetypes (hero, knight, wizard, pirate, astronaut, robot, zombie, princess) |
| **Shared Rig** | 22-bone Mixamo-compatible (single AnimationPlayer for all) |
| **Animations** | 10 each (idle, walk, run, jump, fall, wave, cheer, dance, punch, death) |
| **Optimization** | One AnimationPlayer resource shared across all NPC instances |

---

## 7. Sound Effects & Voice

### 7.1 Kenney Audio Packs (Godot Asset Library - Pre-packaged)

| Asset | Library ID | Content | Format |
|-------|------------|---------|--------|
| Kenney Interface Sounds | 793 | 100 UI sounds | WAV |
| Kenney UI Audio | 796 / 795 | 50 UI sounds | WAV |
| Kenney Voiceover | 247 | Voice clips | OGG/WAV |
| Kenney Digital Audio | 245 | Various | OGG |
| Kenney Sci-Fi Sounds | 246 | Sci-fi | OGG |

**Install:** Godot Editor → AssetLib → Search "Kenney" → Install → appears in `res://addons/kenney-*/`

### 7.2 SFXMint (Godot 4.6+ Editor Plugin)

| Property | Value |
|----------|-------|
| **Source** | https://github.com/sfxmint/sfxmint-godot |
| **License** | MIT (plugin), CC0 1.0 (sounds) |
| **Features** | Editor dock: search, preview, import CC0 sounds to `res://audio/sfxmint/` |
| **Sounds** | 12 platformer set + library |

### 7.3 Procedural Dialogue Blips: Easy SFX

| Property | Value |
|----------|-------|
| **Source** | https://github.com/Saladin2020/easysfx |
| **License** | MIT |
| **Features** | 13 presets including `voice` (typing blips: mid/low/high/kid/elder/monk/auntie/robot) |
| **Integration** | Godot 4.3+ autoload `SfxBank` + `dialogue_blips.gd` for `DialogueBox` |
| **Output** | WAV/OGG generated deterministically from seed |

### 7.4 Additional Libraries

| Source | License | Notes |
|--------|---------|-------|
| SpritePilot | CC0 | 150 SFX, WAV/OGG/MP3, download ZIP |
| Soundinator | CC0 | Retro sounds, MP3 (convert to OGG) |
| Freesound (CC0 filter) | CC0 | Thousands, manual curation needed |
| gdfxr (Godot addon) | MIT | Procedural sfxr in editor |
| jsfxr / ChipTone / Bfxr | CC0 / unrestricted | Browser generators, export WAV |

---

## 8. Environment Textures (PBR Materials)

### 8.1 ambientCG (Primary)

| Property | Value |
|----------|-------|
| **Source** | https://ambientcg.com/ |
| **License** | CC0 1.0 Universal |
| **Content** | 2000+ PBR surfaces, HDRIs, 3D models, decals, atlases, IES, heightmaps |
| **Categories** | Bricks, Concrete, Fabric, Grass, Gravel, Ground, Metal, Paving, Rock, Tiles, Wood, etc. |
| **Maps** | Albedo, Normal (GL/DX), Roughness, Metalness, AO, Displacement, Height |
| **Resolutions** | 1K, 2K, 4K, 8K JPG/PNG |
| **Godot 4 Import** | **Assets2Godot plugin** (recommended) or **AmbientCG Godot plugin** |

**Assets2Godot Plugin:**
- Source: https://github.com/ikonnow/Assets2Godot
- Install: Copy `addons/assets2godot/` to project
- Usage: Editor dock → Poly Haven / ambientCG tabs → drag material to mesh → auto-creates `.tres`

**AmbientCG Godot Plugin:**
- Source: https://github.com/VenitStudios/AmbientCG
- AssetLib ID: 5152
- Auto-generates `StandardMaterial3D.tres` with all maps

### 8.2 Poly Haven

| Property | Value |
|----------|-------|
| **Source** | https://polyhaven.com/ |
| **License** | CC0 |
| **Content** | PBR textures, HDRIs, 3D models |
| **Godot Import** | Assets2Godot plugin or manual |

### 8.3 Kenney Prototype Textures

| Property | Value |
|----------|-------|
| **Source** | Godot Asset Library: "Kenney Prototype Tools" (ID 1630) |
| **License** | CC0 |
| **Use** | Rapid prototyping, blockout |

---

## 9. Godot 4 Plugins & Tools (Verified)

| Plugin | Source | License | Purpose |
|--------|--------|---------|---------|
| **Assets2Godot** | https://github.com/ikonnow/Assets2Godot | GPLv2 | Multi-source asset browser (ambientCG, Poly Haven, BlendKit, local) |
| **AmbientCG Plugin** | https://github.com/VenitStudios/AmbientCG | MIT | Auto-import PBR materials + HDRIs |
| **SFXMint** | https://github.com/sfxmint/sfxmint-godot | MIT | Editor sound library dock |
| **Easy SFX** | https://github.com/Saladin2020/easysfx | MIT | Procedural 8-bit SFX + dialogue blips |
| **gdfxr** | Godot Asset Library | MIT | Procedural sfxr in editor |
| **Scene Manager Tool** | Godot Asset Library (ID 1582) | Community | Scene transitions, loading screens |
| **Kenney Prototype Tools** | Godot Asset Library (ID 1630) | CC0 | Prototype textures on cubes |

---

## 10. Asset Import Checklist (Godot 4)

### For Each GLB Model:
- [ ] Copy to `res://assets/<category>/`
- [ ] FileSystem dock → select → Import tab
- [ ] **Mesh**: Generate Tangents ✅ (for normal maps)
- [ ] **Mesh**: Ensure UV2 for lightmaps (if baking)
- [ ] **Animation**: Enable if rigged; set Loop Mode per clip
- [ ] **Material**: SpatialMaterial → convert to StandardMaterial3D
- [ ] **Textures**: Import as `Lossless` or `VRAM Compressed` (ETC2/ASTC for mobile)
- [ ] **Collision**: Generate convex collision (for static) or trimesh (for complex)

### For PBR Textures (ambientCG via Assets2Godot):
- [ ] Drag material onto MeshInstance3D
- [ ] Verify `.tres` created in `res://assets/materials/`
- [ ] Check all maps assigned (Albedo, Normal, Roughness, AO, Height)
- [ ] Set Normal Map → `Normal Map` mode (not Albedo)
- [ ] Mobile: reduce texture size import → 512px or 1K max

### For Audio:
- [ ] Short SFX (<5s): Import as `AudioStreamWAV` (uncompressed, low CPU)
- [ ] Long/Looped: Import as `AudioStreamOggVorbis` (compressed)
- [ ] Set `Loop Mode` on ambient tracks
- [ ] Bus assignment: `Master` → `SFX` / `Music` / `Voice` buses

---

## 11. Attribution & License Files

Create `res://assets/licenses/` with:

```
res://assets/licenses/
├── QUATERNIUS_LICENSE.txt      (CC0 1.0 Universal)
├── KAYKIT_LICENSE.txt          (CC0 1.0 Universal)
├── VUENA_LICENSE.txt           (CC0 1.0 Universal)
├── EVONX_LICENSE.txt           (CC0 1.0 Universal)
├── KENNEY_LICENSE.txt          (CC0 1.0 Universal)
├── AMIR_LICENSE.txt            (CC0 1.0 Universal)
├── POLYYAI_LICENSE.txt         (CC0 1.0 Universal)
├── GOBKIT_LICENSE.txt          (CC0 1.0 Universal)
├── MINT_LICENSE.txt            (CC0 1.0 Universal)
├── AMBIENTCG_LICENSE.txt       (CC0 1.0 Universal)
├── POLYHAVEN_LICENSE.txt       (CC0)
├── SPRITEPILOT_LICENSE.txt     (CC0 1.0 Universal)
├── SOUNDINATOR_LICENSE.txt     (CC0)
├── SFXMINT_LICENSE.txt         (MIT plugin, CC0 sounds)
├── EASYSFX_LICENSE.txt         (MIT)
└── ASSETS2GODOT_LICENSE.txt    (GPLv2)
```

Each file: copy license text from source website + source URL + download date.

---

## 12. Recommended Folder Structure

```
res://assets/
├── characters/
│   ├── player/
│   │   ├── Regular_Male_FullBody.glb
│   │   └── Regular_Male_Texture.png
│   ├── npcs/
│   │   ├── Universal_Base_Characters/  (Quaternius)
│   │   ├── KayKit_Adventurers/         (KayKit)
│   │   └── Vuena_Blocky/               (Vuena)
│   └── animations/
│       └── UAL_Standard.glb            (Quaternius Universal Animation Library)
├── environment/
│   ├── village/
│   │   └── Medieval_Village_MegaKit/   (Quaternius)
│   ├── forest/
│   │   ├── KayKit_Forest/              (KayKit)
│   │   ├── Amir_Forest/                (Amir)
│   │   └── PolyyAI_Trees/              (Polyy.AI)
│   ├── mountain/
│   │   ├── Gobkit_Nature/              (Gobkit)
│   │   └── Lake_Plane.glb              (Grab3D)
│   └── sky/
│       └── HDRIs/                      (Poly Haven, ambientCG)
├── materials/
│   └── (auto-generated .tres from Assets2Godot)
├── audio/
│   ├── sfx/
│   │   ├── kenney/
│   │   ├── sfxmint/
│   │   └── custom/
│   ├── music/
│   └── voice/
│       └── easysfx_blips/              (procedural dialogue blips)
├── plugins/
│   ├── assets2godot/
│   ├── ambientcg/
│   ├── sfxmint/
│   └── easysfx/
└── licenses/
    └── (all LICENSE.txt files)
```

---

*Inventory compiled for Antigravity. All sources verified CC0/permissive. Update on new asset additions.*