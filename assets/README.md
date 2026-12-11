# Assets Directory

## Structure
- `assets/placeholders/`: Temporary low-poly placeholder meshes, materials, and rigs created during Phase 1/2 prototyping.
- `assets/characters/`: Reserved for Hermes-sourced 3D character models (GLB/FBX with idle/walk/run animations).
- `assets/environment/`: Reserved for Hermes-sourced terrain textures, buildings, trees, and props.
- `assets/audio/`: Reserved for voice clips, ambient audio, and SFX.

## Swapping Placeholders
- Player visuals live inside `scenes/player/player_visual_placeholder.tscn`, decoupled from `scripts/player/player_controller.gd`.
- When Hermes delivers a rigged male `.glb` model, replace or swap the `VisualRoot` child in `scenes/player/player.tscn` and map the animation names (`idle`, `walk`, `run`) in `scripts/player/player_animator.gd`.
