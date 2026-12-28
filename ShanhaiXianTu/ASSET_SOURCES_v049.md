# v050/100 Asset Sources

## Character models
- Source: https://github.com/Vuena/free-low-poly-characters-cc0
- License: CC0 1.0, applies to this eight-character sample pack only.
- Local assets: `assets/characters/knight.glb`, `wizard.glb`, `zombie.glb`, `pirate.glb`, `robot.glb`
- Use: Knight and wizard replace elite enemy appearances; zombie replaces the secret-realm guardian; pirate and robot add two more enemy variants. All are GLB with embedded animation clips and shared Mixamo-compatible skeleton.
- License text: `assets/licenses/CC0-Vuena.txt`

## Combat visual effects
- Source: https://github.com/GeorgeQLe/assets-vfx-particles
- Original assets: Kenney Particle Pack (transparent PNG sprites)
- License: CC0 1.0; see `assets/licenses/CC0-Kenney-Particle-Pack.txt`
- Local assets: `assets/vfx/slash_01.png`, `slash_02.png`, `slash_03.png`, `spark_01.png`, `magic_01.png`, `magic_02.png`, `smoke_01.png`, `fire_01.png`
- Runtime use: slash_01 and spark_01 drive the new attack arc and impact burst.

## Humanoid animation foundation
- Source: https://github.com/Mesh2Motion/mesh2motion-app
- License: CC0 1.0 Universal.
- Local assets already present: `assets/animations/humanoid-base.glb`, `walk.glb`, `jog.glb`, `idle-sword.glb`, `sword-attack.glb`
- These remain the primary player rig and motion clips; the additional knight/wizard/zombie models provide enemy variants.

## Runtime / compatibility
- Models and textures are bundled locally; the game does not need to fetch these assets from third-party servers at runtime.
- WebGL 1.0 rendering path is retained. Texture effects use transparent additive sprites; character files use GLTFLoader.
- Existing procedural models remain as fallbacks if a model fails to load.


## v051 combat animation update
- Enemy character GLBs contain the clips `idle`, `walk`, `run`, `jump`, `fall`, `punch`, and `death`.
- Enemy attack telegraph now plays a one-shot jump/wind-up clip during the opening 0.16 seconds, then transitions to a one-shot punch/attack clip. Death remains a clamped one-shot. Missing clips fall back to the previous available animation.
- No additional external asset files were needed for this iteration; the update uses the already bundled CC0 character files.
