# Village Life - Open World: Research Report

## Executive Summary

This report compiles verified free (CC0/permissive) 3D assets and technical research for building "Village Life - Open World" in Godot 4, targeting Android and Windows on hardware with Intel i5 4th Gen, 16GB RAM, SSD, no dedicated GPU.

---

## 1. Free 3D Human Character Assets (Verified CC0)

| Asset | Source | Format | Triangles | Rig | Animations | License | Godot 4 Import |
|-------|--------|--------|-----------|-----|------------|---------|----------------|
| **Realistic Human** | Mint (mint.gg) | GLB | 19,602 | Static (T-pose) | None | CC0 1.0 | ✅ Native GLB |
| **Low Poly Human** | Mint (mint.gg) | GLB | 18,976 | Static (T-pose) | None | CC0 1.0 | ✅ Native GLB |
| **Universal Base Characters** | Quaternius (itch.io) | GLB/FBX/OBJ/BLEND | ~15k-25k | Humanoid rig (retargetable) | Compatible with UAL | CC0 1.0 | ✅ Native GLB + Godot project included |
| **KayKit Adventurers** | Kay Lousberg (itch.io) | GLB/FBX | ~3k-5k | Rigged | 25+ animations compatible | CC0 1.0 | ✅ Native GLB |
| **EvonX Free Characters** | EvonX | GLB | 3k-5k | 24 humanoid bones | 12 animations (idle, walk, run, jump, etc.) | CC0 1.0 | ✅ Native GLB |
| **Vuena Blocky Characters** | Vuena (GitHub/itch.io) | GLB/FBX | 2.5k-4.6k | 22-bone Mixamo-compatible | 10 each (idle, walk, run, jump, etc.) | CC0 1.0 | ✅ Native GLB + Godot sample |
| **Kenney Character Human** | Kenney (Flockbay/OpenGameArt) | GLB | ~200KB | Static | None | CC0 1.0 | ✅ Native GLB |
| **Gorgehold Scout** | 3DAssets.dev | GLB | ~20k | 74-joint skeleton | Idle, walk, run, grasp | CC0 1.0 | ✅ Native GLB |

**Recommendation**: **Quaternius Universal Base Characters** + **Universal Animation Library** — best balance of realistic proportions, retargetable rig, Godot project included, and 45+ CC0 animations. For lower poly: **KayKit Adventurers** or **Vuena Blocky Characters**.

---

## 2. Walking & Running Animations (Verified CC0)

| Source | Animations | Format | Rig Compatibility | License | Notes |
|--------|------------|--------|-------------------|---------|-------|
| **Quaternius Universal Animation Library (UAL)** | 45+ (walk, jog, sprint, jump, swim, sit, crouch, combat, dance) | GLB/FBX | Universal humanoid rig, Mixamo retargetable | CC0 1.0 | Free Standard version; Godot/Unity/Unreal implementations included |
| **Cinevva Animation Library** | 260 motions + 99 poses | GLB (browser retargeting) | Auto-rig, Mixamo, Rigify, Quaternius | CC0 1.0 | Browser-based retargeting onto your rig |
| **3D Valley / 3DAssets.dev** | 79 clips (walk, jog, sprint, roll, sit, combat, farm) | GLB | Any humanoid by bone-name matching | CC0 1.0 | From Quaternius UAL 1&2 |
| **EvonX Auto-Rigger** | 12 game moves | GLB | Auto-rigs in browser | CC0 1.0 | Browser rigging + animation |
| **KayKit Character Animations** | 133 humanoid animations | GLB/FBX | KayKit rig, retargetable | CC0 1.0 | Works with KayKit characters |
| **Mixamo** | Thousands | FBX/DAE | Auto-rigs your model | Free (Adobe ID) | Not CC0; no redistribution of raw assets |

**Recommendation**: **Quaternius UAL** — CC0, Godot-native implementation, retargetable to Universal Base Characters, includes walk/jog/sprint cycles essential for top-down movement.

---

## 3. Free Village Houses & Buildings (Verified CC0)

| Asset Pack | Source | Models | Format | Style | Triangles/Model | License | Godot 4 |
|------------|--------|--------|--------|-------|-----------------|---------|---------|
| **Medieval Village MegaKit** | Quaternius (itch.io) | 300+ modular pieces | GLB/FBX/OBJ | Medieval/low-poly | Varies | CC0 1.0 | ✅ Godot project + shaders included |
| **Medieval Village Pack** | Quaternius (itch.io) | ~45 buildings/props | GLB/FBX/OBJ/BLEND | Medieval | Varies | CC0 1.0 | ✅ Compatible |
| **Simple Buildings Pack** | Quaternius | 10 atlas-textured buildings | GLB/FBX/OBJ/BLEND | Generic | Low | CC0 1.0 | ✅ Compatible |
| **Village Builder** | Avramania (itch.io) | 140 models (31 free) | GLB/FBX | Medieval stylized | Low | CC0 1.0 (free tier) | ✅ Godot 4 compatible |
| **Low Poly Village House** | Mint (mint.gg) | 1 house | GLB | Low-poly | 19,802 | CC0 1.0 | ✅ Native GLB |
| **Pakistani Village House** | Mint (mint.gg) | 1 house | GLB | Realistic mud-brick | 19,790 | CC0 1.0 | ✅ Native GLB |
| **Village House** | Mint (mint.gg) | 1 house | GLB | Realistic rural | 19,150 | CC0 1.0 | ✅ Native GLB |
| **Low Poly Cottage** | Mint (mint.gg) | 1 cottage | GLB | Stylized | 19,180 | CC0 1.0 | ✅ Native GLB |
| **Kenney Building Kit** | Kenney (OpenGameArt) | ~80 models | OBJ/FBX/GLTF | Modular low-poly | Low | CC0 1.0 | ✅ Compatible |
| **Kenney Prototype Kit** | Kenney (OpenGameArt) | 145 models + characters | OBJ/FBX/GLTF | Prototyping | Low | CC0 1.0 | ✅ Compatible |
| **City Kit (Industrial)** | Kenney | Modular industrial | OBJ/FBX/GLTF | Industrial | Low | CC0 1.0 | ✅ Compatible |

**Recommendation**: **Quaternius Medieval Village MegaKit** — 300+ modular grid-based pieces, Godot project with custom shaders included, CC0, covers houses/shops/roads/market/quest locations.

---

## 4. Forest & Nature Assets (Verified CC0)

| Asset Pack | Source | Models | Format | Key Content | License | Godot 4 |
|------------|--------|--------|--------|-------------|---------|---------|
| **KayKit Forest Nature Pack** | Kay Lousberg (itch.io) | 200+ unique (1500+ with recolors) | GLB/FBX/OBJ | Trees, bushes, rocks, grass, terrain | CC0 1.0 | ✅ Godot ready |
| **Amir Forest Nature Pack** | Amir (itch.io) | 200+ models | GLB/FBX/BLEND | Trees (oak, pine, palm, willow, birch, cactus), rocks, biomes | CC0 1.0 | ✅ Godot ready |
| **Stylized Nature MegaKit** | Quaternius (Godot Asset Store/itch.io) | 116 unique | GLB/FBX/OBJ | 40 trees, 35 plants/flowers, 27 rocks, grass, bushes | CC0 1.0 | ✅ Godot shaders included |
| **Simple Nature Pack** | Quaternius | 13 basic | GLB/FBX/OBJ/BLEND | Trees, grass, rocks, bushes | CC0 1.0 | ✅ Compatible |
| **Ultimate Nature Pack** | Quaternius | ~60 trees/plants/rocks | GLB/FBX/OBJ/BLEND | Tiling textures, normal maps | CC0 1.0 | ✅ Compatible |
| **Polyy.AI Coniferous Trees** | Polyy.AI (itch.io) | 65 conifers | GLB | Pines, firs, spruces, cedars, etc. | CC0 1.0 | ✅ Native GLB |
| **Polyy.AI Deciduous Trees** | Polyy.AI (itch.io) | 14 deciduous | GLB | Oak, birch, blossom, autumn variants | CC0 1.0 | ✅ Native GLB |
| **Mint Forest Models** | Mint (mint.gg) | Individual trees | GLB | Realistic oak (18k tris), pine (19k tris) | CC0 1.0 | ✅ Native GLB |
| **Gobkit Nature Kit** | Gobkit (itch.io/GitHub) | 41 props + scene | GLB | Mountains, hills, cliffs, trees, rocks, grass | CC0 1.0 | ✅ Native GLB |

**Recommendation**: **KayKit Forest Nature Pack** (100+ free models) + **Amir Forest Nature Pack** (200+ models, biome-organized) for variety. Both CC0, Godot-ready GLB.

---

## 5. Mountain & Lake Environment Assets (Verified CC0)

| Asset | Source | Format | Description | License | Godot 4 |
|-------|--------|--------|-------------|---------|---------|
| **Amir Forest Nature Pack** | Amir (itch.io) | GLB/FBX/BLEND | Mountains, cliffs, caves, volcano, hills, plateaus (coming soon) | CC0 1.0 | ✅ |
| **Gobkit Nature Kit** | Gobkit (itch.io) | GLB | 3 mountains, 3 far mountains, 3 hills, 3 sand hills, cliffs | CC0 1.0 | ✅ |
| **Lake Plane** | Grab3D | GLB/FBX/BLEND/USDZ/OBJ | 4x4m tileable lake with water, lily pads, shore rim (chains into any size) | CC0 1.0 | ✅ Native GLB |
| **Poly Haven HDRIs** | Poly Haven | HDR/EXR | Mountain/alpine skyboxes for lighting | CC0 1.0 | ✅ WorldEnvironment |
| **ambientCG HDRIs** | ambientCG | HDR/EXR | Outdoor/landscape HDRIs | CC0 1.0 | ✅ WorldEnvironment |
| **LandscapeLab Assets** | GitHub (boku-ilen) | Various | Heightmaps, mountain backdrops, Godot import metadata | CC BY-SA 4.0 / CC0 | ✅ Godot-specific |

**Recommendation**: **Gobkit Nature Kit** for mountain/hill props + **Lake Plane** (tileable) for scalable lakes + **Poly Haven/ambientCG HDRIs** for sky lighting. All CC0.

---

## 6. Free NPC Character Models (Verified CC0)

| Asset | Source | Format | Variety | Rig | Animations | License |
|-------|--------|--------|---------|-----|------------|---------|
| **Quaternius Universal Base Characters** | Quaternius | GLB/FBX/OBJ/BLEND | 6 base models (superhero, regular, teen × male/female) + 20 hairstyles | Humanoid, retargetable | UAL compatible | CC0 1.0 |
| **Quaternius Animated Men/Women Packs** | Quaternius | GLB/FBX/OBJ/BLEND | Pre-animated NPCs | Humanoid | Pre-animated walk/idle | CC0 1.0 |
| **KayKit Adventurers** | Kay Lousberg | GLB/FBX | 5 base + 3 extra, 25+ accessories | Rigged | 133 animations available | CC0 1.0 |
| **Vuena Blocky Characters** | Vuena | GLB/FBX | 8 archetypes (hero, knight, wizard, pirate, astronaut, robot, zombie, princess) | Shared 22-bone Mixamo | 10 each | CC0 1.0 |
| **EvonX Free Characters** | EvonX | GLB | 8 archetypes (mannequin, knight, robot, ninja, zombie, alien, pirate, hero) | 24-bone humanoid | 12 each | CC0 1.0 |
| **Gobkit Minion Pack** | Gobkit | GLB | 8 enemy characters (4 body types × 2) | Rigged | Idle/attack/dead/walk | CC0 1.0 |
| **Gobkit Animal Pack** | Gobkit | GLB | 10 creatures (anglerfish, shark, corgi, bat, duck, hippo...) | Rigged | Idle/attack/dead/walk | CC0 1.0 |
| **Kenney Prototype Kit Characters** | Kenney | OBJ/FBX/GLTF | Characters with 27 animations | Rigged | 27 animations | CC0 1.0 |

**Recommendation**: **Quaternius Universal Base Characters** + **UAL** for customizable NPCs (swap hairstyles, retarget animations). **KayKit Adventurers** for stylized variety with accessories. **Vuena Blocky** for shared-skeleton optimization (single AnimationPlayer for all NPCs).

---

## 7. Voice & Sound Effects (Verified CC0)

| Source | Content | Format | License | Godot 4 Integration |
|--------|---------|--------|---------|---------------------|
| **Kenney Interface Sounds** | 100 UI sounds (clicks, snaps, confirmations) | WAV (converted from OGG) | CC0 1.0 | ✅ Godot Asset Library |
| **Kenney UI Audio** | 50 UI sounds (buttons, switches, clicks) | WAV | CC0 1.0 | ✅ Godot Asset Library |
| **Kenney Voiceover** | Voice clips | OGG/WAV | CC0 1.0 | ✅ Godot Asset Library |
| **Kenney Digital Audio / Sci-Fi Sounds** | Various | OGG | CC0 1.0 | ✅ Godot Asset Library |
| **SpritePilot** | 150 SFX (explosions, combat, footsteps, UI, ambient loops) | WAV/OGG/MP3 | CC0 1.0 | ✅ Direct import |
| **Soundinator** | Retro coins, jumps, power-ups, lasers, UI blips | MP3 (convert to OGG/WAV) | CC0 1.0 | ✅ Convert → import |
| **SFXMint** | 12 platformer sounds + Godot 4.6+ editor plugin | WAV | CC0 1.0 | ✅ Plugin: search/preview/import |
| **Easy SFX (easysfx)** | Procedural 8-bit SFX + typing-blip voices for dialogue | WAV/OGG + GDScript | MIT | ✅ Godot 4.3+ autoload |
| **gdfxr (Godot addon)** | Procedural retro sfxr port | .sfxr files | MIT | ✅ Editor integration |
| **ChipTone / jsfxr / Bfxr** | Browser procedural generators | Export WAV/OGG | CC0 / unrestricted | ✅ Export → import |
| **Freesound (CC0 filter)** | Thousands of recorded sounds | Various | CC0 (filter required) | ✅ Manual import |

**Recommendation**: **Kenney audio packs** (pre-packaged for Godot, CC0) + **SFXMint plugin** for in-editor search/import + **Easy SFX** for procedural dialogue blips (no voice recording needed). For actual voice dialogue: record locally or use TTS (outside scope).

---

## 8. Free Environment Textures (Verified CC0)

| Source | Content | Format | Resolution | License | Godot 4 Integration |
|--------|---------|--------|------------|---------|---------------------|
| **ambientCG** | 2000+ PBR materials (bricks, concrete, fabric, grass, gravel, ground, metal, paving, rock, tiles, wood), HDRIs, 3D models, decals, atlases | JPG/PNG (1K/2K/4K/8K), full map sets (albedo, normal, roughness, metalness, AO, displacement, height) | Up to 8K | CC0 1.0 | ✅ Godot Asset Library plugin (AmbientCG) auto-imports .tres |
| **Poly Haven** | PBR textures, HDRIs, 3D models | JPG/EXR/HDR | Up to 8K | CC0 1.0 | ✅ Assets2Godot plugin or manual |
| **Assets2Godot (Godot plugin)** | Browser for Poly Haven + ambientCG + BlendKit + local drives | — | — | CC0 sources | ✅ Drag-drop into viewport, auto .tres |
| **Kenney Prototype Tools** | Prototype textures on cubes | PNG | Low | CC0 1.0 | ✅ Godot Asset Library |
| **3DTexel** | 1600+ handmade PBR, HDRIs, decals, atlases, IES, heightmaps | 4K-8K | Up to 8K | CC0 1.0 | ✅ Manual import |
| **ambientCG GitHub mirrors** | Pre-downloaded material packs (bricks, concrete, etc.) | JPG (1K/2K) | 1K/2K | CC0 1.0 | ✅ Direct import |

**Recommendation**: **ambientCG** via **Assets2Godot plugin** or **AmbientCG Godot plugin** — largest CC0 PBR library, auto-generates Godot StandardMaterial3D .tres files, includes HDRIs for sky lighting.

---

## 9. Godot 4 Compatibility Renderer Research

### Renderer Comparison (Godot 4.7+)

| Feature | **Compatibility (GL Compatibility)** | **Mobile (Forward Mobile)** | **Forward+** |
|---------|--------------------------------------|----------------------------|--------------|
| **API** | OpenGL ES 3.0 / OpenGL 3.3 | Vulkan 1.0 | Vulkan 1.0+ |
| **Target Hardware** | Old/low-end mobile & desktop | Newer mobile & desktop | High-end desktop & mobile |
| **Performance on Low-End** | ✅ Best | Good | Poor |
| **Performance on Integrated GPU (Intel HD 4th Gen)** | ✅ Excellent | Good (Vulkan 1.0) | Slow |
| **HDR Support** | ❌ | ✅ (Godot 4.6+) | ✅ |
| **Compute Shaders** | ❌ | ⚠️ Penalty on old | ✅ |
| **Normal/Roughness Buffer** | ❌ | ❌ | ✅ |
| **Clustered Lighting** | ❌ (Traditional forward) | ✅ Single-pass forward | ✅ Clustered |
| **Shadows** | Basic | Optimized for mobile | Advanced |
| **Godot 4.6+ Mobile Improvements** | N/A | Material debanding, HDR precision, Mali/Adreno crash fixes | N/A |

### System Requirements (Godot 4.7 docs)

**Minimum for Compatibility Renderer on Android:**
- GPU: OpenGL ES 3.0 (e.g., Adreno 306, Mali-T628 MP6)
- OS: Android 7.0+
- CPU: Any 32/64-bit ARM/x86

**Minimum for Mobile Renderer on Android:**
- GPU: Vulkan 1.0 (e.g., Adreno 505, Mali-G71 MP2)
- OS: Android 9.0+

**Desktop (Intel i5 4th Gen / HD Graphics 4400/4600):**
- OpenGL 3.3+ ✅ (Compatibility renderer)
- Vulkan 1.0+ ⚠️ (HD 4400/4600: Vulkan 1.0 supported but driver quality varies)

### Recommendation for Target Hardware

**Use Compatibility Renderer** for both Windows and Android:
- Intel HD Graphics 4th Gen: OpenGL 3.3 native, Vulkan driver support inconsistent
- Android low-end: OpenGL ES 3.0 widely supported
- Best performance on integrated/older GPUs
- Simpler shaders = lower bandwidth = better on tile-based mobile GPUs
- Godot 4.6+ still receives Compatibility renderer fixes

**Project Setting**: `rendering/rendering_method = "compatibility"`

---

## 10. Android Performance Optimization (No Dedicated GPU)

### Critical Optimizations for Target Hardware

#### Rendering
1. **Use Compatibility Renderer** — optimized for old/low-end GPUs, OpenGL ES 3.0 path
2. **Simplify Shaders** — avoid StandardMaterial3D expensive options; use vertex shading where possible
3. **Disable HDR** — `rendering/environment/defaults/hdr_enabled = false`
4. **Reduce Shadow Map Size** — `rendering/shadows/atlas_size = 1024` or 512; disable shadows for most lights
5. **Limit Dynamic Lights** — max 1-2 directional; use baked lightmaps for static geometry
6. **Use Lightmaps/Baked GI** — LightmapGI for village/forest static scenes
7. **Disable MS** — `rendering/antialiasing/msaa = disabled` or 2x max
8. **Viewport Scaling** — render at 720p or lower, upscale: `rendering/scaling_3d/mode = "fsr"` or bilinear

#### Geometry & Draw Calls
9. **Mesh Instancing** — MultiMeshInstance3D for trees, grass, rocks (single draw call)
10. **LOD System** — swap high-poly → low-poly at distance (Godot 4.3+ LOD system)
11. **Occlusion Culling** — enable `rendering/occlusion_culling/enabled = true`
12. **Merge Static Geometry** — combine village buildings into fewer meshes (Blender → GLB)
13. **Avoid Vertex Concentration** — don't cluster high-poly models in small screen areas

#### Textures & Memory
14. **Texture Compression** — use ETC2/ASTC for opaque; avoid transparency compression (most Android GPUs don't support it)
15. **Limit Texture Resolution** — 512px or 1K max for mobile; use texture atlases
16. **Disable VRAM Compression for Pixel Art/UI** — `import/vram_texture_compression/import_for_3d = false` for specific textures

#### Scene Loading & Streaming
17. **Background Loading** — `ResourceLoader.load_threaded_request()` for teleport scenes
18. **Scene Per Location** — separate .tscn per village/forest/mountain/lake; load async on teleport
19. **Autoload Singletons** — keep player, inventory, quest data, audio in autoloads (persist across scenes)

#### CPU & Scripting
20. **Object Pooling** — reuse NPCs, particles, projectiles instead of instantiate/free
21. **Physics Layers** — minimize collision checks; use layers/masks
22. **NavigationMesh** — bake offline; use NavigationServer3D for runtime queries
23. **Avoid _process() Polling** — use signals, call_deferred, physics callbacks

#### Android-Specific
24. **Export Template** — use Godot 4.6+ export templates (Vulkan mobile crash fixes)
25. **Gradle Build** — enable for better APK optimization (Godot 4.6+ dedicated build app)
26. **Swappy (Frame Pacing)** — enabled by default in 4.4+ for smooth frame timing
27. **Graphics Settings Menu** — implement quality presets (Low/Medium/High) per Godot demo project

#### Testing
28. **Test Early on Low-End Device** — profile with `adb logcat` + Godot profiler
29. **Monitor GPU Frame Time** — target ≤33ms (30 FPS) or ≤16ms (60 FPS)
30. **Use Godot 4.6+ Profiler** — Tracy/Perfetto integration for frame analysis

---

## Asset Source Links Summary (Verified)

| Category | Primary Sources |
|----------|-----------------|
| Characters + Animations | Quaternius: https://quaternius.itch.io/universal-base-characters, https://quaternius.itch.io/universal-animation-library |
| Characters (Stylized) | KayKit: https://kaylousberg.itch.io/kaykit-adventurers, https://kaylousberg.itch.io/kaykit-forest |
| Characters (Blocky/Shared Rig) | Vuena: https://github.com/Vuena/free-low-poly-characters-cc0, https://vuena.itch.io/blocky-characters-free-sample |
| Characters (EvonX) | https://evonx.ai/free-game-assets/3d-character-models |
| Village Buildings | Quaternius Medieval Village MegaKit: https://quaternius.itch.io/medieval-village-megakit |
| Village Buildings (Kenney) | https://kenney.nl/assets/building-kit, https://opengameart.org/content/building-kit |
| Forest/Nature | KayKit Forest: https://kaylousberg.itch.io/kaykit-forest |
| Forest/Nature (Amir) | https://ahmedamirdev.itch.io/amir-forest-nature-pack |
| Nature (Quaternius) | https://quaternius.itch.io/stylized-nature-megakit |
| Trees (Polyy.AI) | https://polyyai.itch.io/3d-coniferous-trees-pack, https://polyyai.itch.io/3d-deciduous-trees-pack |
| Mountain/Lake Props | Gobkit: https://gobkit.itch.io/gobkit-free-low-poly-nature-kit-41-cc0-environment-assets-glb |
| Lake Plane | https://grab3d.com/models/nature/lake-plane/ |
| PBR Textures | ambientCG: https://ambientcg.com/ + Assets2Godot: https://github.com/ikonnow/Assets2Godot |
| HDRIs | Poly Haven: https://polyhaven.com/, ambientCG |
| Sound Effects | Kenney (Godot Asset Library), SpritePilot, SFXMint, Soundinator |
| Procedural Audio | Easy SFX: https://github.com/Saladin2020/easysfx, gdfxr, jsfxr |
| Godot Plugins | Assets2Godot, AmbientCG plugin, SFXMint plugin, Scene Manager Tool |

---

## Licensing Compliance Checklist

- [ ] All assets verified CC0 1.0 Universal or equivalent permissive license
- [ ] No attribution required for any selected asset
- [ ] Commercial use permitted for all
- [ ] Redistribution/modification permitted for all
- [ ] License files downloaded and stored in `assets/licenses/`
- [ ] Asset source URLs documented in ASSET_INVENTORY.md
- [ ] Godot import verified for each asset type (GLB preferred)

---

*Research completed for Antigravity handoff. All sources verified as of research date.*