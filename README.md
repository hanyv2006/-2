# 秘境猎宝 · 横屏动作版 v3.2.0

在线入口：https://hanyv2006.github.io/-2/

## v3.2.0：接入 Rapier 3D 物理引擎
### 引擎与碰撞
- 引入官方 Rapier JavaScript/WASM 兼容包：@dimforge/rapier3d-compat 0.19.3。
- 建立带重力的 3D 物理世界，固定时间步长受帧时间限制。
- 将程序化地形高度网格转换为 Rapier trimesh 静态碰撞体。
- 主角新增动态刚体与胶囊碰撞体（半高 0.48、半径 0.38），启用摩擦、阻尼和锁定旋转。
- 移动摇杆改为驱动刚体水平速度；人物根节点从刚体位置同步。
- 跳跃使用刚体竖直速度和物理重力；闪避使用刚体速度脉冲。
- 程序化树木、岩石以及后续异步载入的 GLB 树木/岩石创建 Rapier 固定球形碰撞代理。
- 保留 Rapier 初始化失败时的旧移动逻辑回退，避免物理 CDN/WASM 加载失败导致游戏完全不能操作。
- 修复物理世界初始化顺序：场景程序化障碍列表在物理初始化之前创建；角色胶囊中心高度与 1.72 高度胶囊的几何中心对齐。

## 本轮 GitHub 源码与文档
- https://github.com/dimforge/rapier.js
  - 该仓库已迁移；实际包使用官方 npm/CDN 包 @dimforge/rapier3d-compat。
- https://rapier.rs/docs/user_guides/javascript/
  - 参考 World、RigidBody、Collider、trimesh 和 step 更新流程。
- 当前尚未给每只怪物建立独立刚体，也尚未完成所有攻击命中使用 Rapier shape cast；怪物AI当前仍保留原移动逻辑。
- 当前树木/岩石使用球形代理，后续应按模型尺寸替换为 capsule/cuboid/convex hull，避免碰撞范围过大或过小。

## 测试状态
- 已提交代码并做静态检查：Rapier import、地形 trimesh、主角 capsule、重力、物理 step、障碍物 collider、初始化失败回退均存在。
- 尚未在真实浏览器/手机上验证 WASM 下载、碰撞手感和性能；必须在部署后测试。
- 重点验收：移动停止时是否滑行、跳跃是否落地、树木/岩石阻挡、坡面地形、手机帧率，以及 CDN/WASM 被拦截时是否回退正常。

## 下一步 v3.3.0
- 给怪物建立独立刚体/碰撞体，统一受击击退和地面贴合。
- 用 Rapier shape cast/ray cast 做近战命中与地面探测。
- 用胶囊/凸包替代简单球形障碍代理。
- 检查物理时间步、角色地面摩擦和坡面可行走角度，避免脚滑与弹跳。
