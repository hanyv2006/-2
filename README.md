# 秘境猎宝 · 横屏动作版 v2.4.0

在线入口：https://hanyv2006.github.io/-2/

## v2.4.0：主角修仙服装视觉重做（第一阶段）
- 保留 Quaternius Universal Base Characters 的原始 CC0 Humanoid GLB 骨架和现有动画，避免更换模型导致动画/武器挂点失效。
- 在 HeroVisualRoot 下增加独立 CultivatorRobeVisual 服装层：深蓝长袍外观、金色中线、腰带与扣件、肩部护甲、袖口、立领和背部披风。
- 服装层与角色视觉根节点一起移动/转向/贴合坡面，不改变 GLB 骨骼、动画 mixer 和碰撞根节点。
- 服装目前是第一阶段视觉覆盖件，尚未进行骨骼蒙皮；快速跑动、手臂大幅攻击时可能出现局部穿插，后续需要替换为真正 skinned outfit。

## GitHub 资源研究
- https://github.com/NoLimitNexus/game-models
  - 阅读 README、library/ours/manifest.json、library/animations/roles.json。
  - 该项目提供统一 KayKit Rig_Medium 的 Body.glb、long hair、tunic、trousers、boots 等 skinned parts，并说明服装与动画共用同一骨架。
  - 其骨架与当前 Quaternius Universal Base Characters 不同，不能把这些 skinned parts 直接挂到当前人物上；因此本轮没有直接混用，以免骨骼错位/模型穿插。
- https://quaternius.com/packs/universalbasecharacters
  - 当前主角基础模型来源，Humanoid rig，CC0，支持 glTF。
- https://github.com/programasweights/avatar
  - 检查了现用 character.glb 的来源说明与骨骼保留方式。

## 下一步
1. 获取与当前 Quaternius Humanoid rig 对应的模块化长发、长袍、护腕、靴子，或将角色统一迁移到 KayKit Rig_Medium 后再使用 NoLimitNexus skinned parts。
2. 对服装做真正骨骼蒙皮，不再依赖静态覆盖几何。
3. 加入头发骨骼/披风摆动、布料动态和武器手部 socket 对齐。
4. 做实际移动、跳跃、攻击动作的模型穿插检查。
