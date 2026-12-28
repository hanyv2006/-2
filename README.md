# 秘境猎宝 · 横屏动作版 v1.9.0

在线入口：https://hanyv2006.github.io/-2/

## v1.9.0 更新
- 轻击连招改为三段计时窗口：连续输入在 1.05 秒窗口内推进，超时重置。
- 三段剑击分别使用不同弧度、尺寸、颜色和粒子数量；第三段作为终结重击。
- 命中时按连击段数施加不同击退速度与伤害，怪物受击后短暂后退，再恢复追击。
- 保留命中停顿、镜头震动、血液粒子、纹理剑气与目标锁定系统。

## GitHub 源码研究（本轮）
- https://github.com/kiarashfa/Samurai
  - 阅读 src/animation/Attack.js。参考了攻击动作单独管理、攻击窗口、目标锁定和击中回调的思路；没有直接复制其 motion-warp 类，因为当前项目尚无同等角色控制器架构。
- https://github.com/hh-hang/three-player-controller
  - 阅读 src/systems/AnimationSystem.ts。参考了动作切换、交叉淡入、LoopOnce 覆盖动作和 locomotion 状态分层。
- 采用上述架构思路，在现有单文件 Three.js 原型内实现计时连击窗口、动作时长差异、递增剑气与击退反馈；未引入会破坏静态网页兼容性的 npm 依赖。

## 下一步
- 把单文件逐步拆分为 player/combat/vfx/world/ui 模块。
- 引入可靠的角色骨骼动作集并做骨骼重定向验证。
- 增加攻击命中帧事件，令伤害、击退、hit-stop 与 VFX 同步，而非按按钮瞬间判定。
- 优化移动端性能与地图碰撞。
