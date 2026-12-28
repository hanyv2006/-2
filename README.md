# 秘境猎宝 · 横屏动作版 v2.2.0

在线入口：https://hanyv2006.github.io/-2/

## v2.2.0：地形坐标修正与多点地面探测
- 修正 PlaneGeometry 经 X 轴 -90° 旋转后，局部 Y 对应世界 -Z 的坐标符号问题。地形网格顶点现使用 terrainHeight(localX, -localY)，与角色世界坐标采样一致。这是角色看似仍陷入地面的重要潜在原因。
- 主角使用胶囊半径范围内的多点地面探测：中心与前后左右采样，取最高支撑高度，降低脚底/胶囊边缘穿入地形的风险。
- 增加 getGroundNormal(x,z)，为下一步角色沿坡面倾斜、Foot IK 提供法线。
- 保留主角与异兽共享 terrainHeight 的地面高度源。

## 本轮 GitHub 源码研究
- https://github.com/hh-hang/three-player-controller
  - 阅读 src/utils/capsuleCollision.ts：GroundProbeQuery、圆柱地面探测、支撑面法线过滤和多点探测设计。
  - 阅读 src/PlayerController.ts：角色胶囊、碰撞世界和 CharacterMovement 的职责分层。
  - 阅读 src/plugins/foot-ik/FootIK.ts：脚掌地面采样、双骨骼 IK 和骨盆补偿设计。
- 本项目仍使用轻量自定义地形高度场；尚未把该仓库的 BVH 胶囊碰撞系统完整移植，不能把当前改动描述为完整物理碰撞。

## 下一步
- 把角色碰撞胶囊和环境障碍碰撞纳入统一移动求解。
- 基于 getGroundNormal 加入坡面倾斜和脚部 IK。
- 重新设计主角骨骼模型、服装和动作绑定，确认动画骨骼兼容。
