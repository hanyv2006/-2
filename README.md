# 秘境猎宝 · 横屏动作版 v2.0.0

在线入口：https://hanyv2006.github.io/-2/

## v2.0.0：地面穿模修复与主角模型重做
- 新增 GLB 模型包围盒归一化：自动测量模型真实高度，按目标高度缩放，并将模型最低点对齐角色根节点地面基准。
- 主角 GLB 重新按 2.7 世界单位高度适配，不再使用固定 scale=1.35；保留现有骨骼动画与武器挂载逻辑。
- Fox 怪物 GLB 按 2.25 世界单位高度适配，消除模型原点/导出枢轴不一致造成的地下偏移。
- 怪物根节点增加地面锚定，主角垂直位置增加非负约束，避免普通移动或动画更新将角色根节点压入地面。
- 角色模型与根节点分离：根节点负责移动/跳跃/碰撞基准，GLB 子模型负责视觉表现。

## 本轮 GitHub 源码研究
- https://github.com/hh-hang/three-player-controller
  - 阅读 capsuleCollision.ts 的地面体积探测接口、胶囊支撑面筛选、法线坡度判断。
  - 项目 README 介绍了 capsule collision、ground volume probe、Foot IK、BVH。
- https://github.com/kiarashfa/Samurai
  - 阅读 world/Ground.js 和 world/Terrain.js，研究 CPU/GPU 地面高度一致性，避免模型与渲染地面高度不一致。
- 参考原则：统一地面高度来源；模型包围盒底部对齐根节点；角色碰撞体与视觉模型分离。
- 本轮尚未将完整 capsule/BVH 碰撞控制器移植到现有单文件项目；当前版本先做根节点与模型枢轴修正，后续需要再增加真实碰撞体与地面探测。

## 需要实际测试
- 主角在平地、跳跃落地、闪避、攻击期间是否仍贴地。
- Fox 怪物在追击、受击击退和死亡前是否保持脚底贴地。
- 外部 GLB 加载失败时程序化主角/怪物回退是否正常。

## 下一步
- 评估将 Rapier 或 three-player-controller 的 capsule ground probe 移植进项目。
- 增加坡地/台阶地面高度采样，替代当前 y=0 平地锚定。
- 重新制作主角头身比例、服装、发型、护甲和武器挂点；补齐脚底阴影与脚部 IK。
