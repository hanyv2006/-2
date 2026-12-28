# 秘境猎宝 · 横屏动作版 v2.1.0

在线入口：https://hanyv2006.github.io/-2/

## v2.1.0：共享地形高度与角色落地
- 阅读 hh-hang/three-player-controller：重点参考其胶囊碰撞、Ground Probe、角色移动控制和 Foot IK 设计。
- 阅读 kiarashfa/Samurai：参考 Terrain/Ground 共享高度场的思路。
- 主角不再固定站在 y=0；移动、跳跃和闪避后，根节点 y = terrainHeight(x,z) + jumpY。
- 异兽生成、追击、击退后均按同一 terrainHeight(x,z) 重新贴地。
- 新增角色半径边界约束，避免角色走出当前地形网格边缘后掉落。
- 继续保留 GLB 包围盒归一化和主角/异兽根节点分离。

## GitHub 源码
- https://github.com/hh-hang/three-player-controller
  - README、src/utils/capsuleCollision.ts、src/PlayerController.ts：胶囊地面探测、碰撞体和角色控制架构。
- https://github.com/kiarashfa/Samurai
  - src/world/Ground.js、src/world/Terrain.js：同一高度场同时服务渲染地面与角色位置。
- 当前版本尚未完整集成 BVH 胶囊碰撞与 Foot IK；先解决角色与地形高度不同步，后续再逐步加入物理碰撞和脚掌贴地。

## 测试重点
1. 在平缓地形和起伏地形移动，检查脚底是否跟随地表。
2. 跳跃/闪避后检查落点高度。
3. 怪物追击、击退时检查是否陷地。
4. 走到地图边缘检查是否会掉出地形。
