# 山海仙途网页版素材来源 · v023/100

| 资源 | 来源 | 用途 | 许可状态 |
|---|---|---|---|
| Soldier.glb | https://github.com/mrdoob/three.js/tree/dev/examples/models/gltf | 临时验证外部骨骼角色与 Idle/Walk/Run 动画加载 | 远程加载；模型自身再分发许可尚待核验，不打包分发 |
| grasslight-big.jpg | https://github.com/mrdoob/three.js/tree/dev/examples/textures/terrain | 草地地表纹理 | three.js 示例资源；单独资源声明仍待核验 |

## 说明
- 本次先验证真实外部 GLB 骨骼模型加载流程，Soldier 是示例角色，不是最终修仙主角美术。
- 下一步替换为 Quaternius 官方 CC0 人物/怪物资源，并记录对应官方许可。
- 外部资源加载失败时保留兼容模型，避免整个场景黑屏。


## v048/100 · CC0 humanoid motion pack
- Project: Mesh2Motion — https://github.com/Mesh2Motion/mesh2motion-app
- Asset directory: https://github.com/Mesh2Motion/mesh2motion-app/tree/main/static/assets/human
- License: CC0 1.0 Universal — https://github.com/Mesh2Motion/mesh2motion-app/blob/main/LICENSE-CC0.MD
- Humanoid variation: `human/variations/sintel.glb`
- Walk: `human/animations/walk.glb`
- Jog: `human/animations/jog.glb`
- Sword idle: `human/animations/idle-sword.glb`
- Sword attack: `human/animations/sword-attack.glb`

These GLB files are loaded at runtime through Three.js r124 GLTFLoader. The game checks animation track names against the donor rig before switching from the built-in character. If loading or compatibility checks fail, the original character and its built-in motions remain visible.


## Bundled v048/100 files
The following CC0 files are now included locally in `ShanhaiXianTu/assets/animations/` and no longer need a runtime connection to the source repository:
- `humanoid-base.glb` (Mesh2Motion human base variation)
- `walk.glb`
- `jog.glb`
- `idle-sword.glb`
- `sword-attack.glb`

Runtime paths are relative to the game folder so the animation assets can be used by a local JoiPlay copy after the complete game folder is downloaded.
