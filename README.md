# 秘境猎宝 · 横屏动作版 v1.8.0

在线入口：https://hanyv2006.github.io/-2/

## v1.8.0 更新
- 新增命中停顿（Hit Stop）：普通命中约 55ms，击杀约 105ms；停顿计时使用真实帧时间，避免冻结后无法恢复。
- 新增基于 trauma 的镜头震动：普通命中与击杀采用不同强度，震动逐渐衰减。
- 以上反馈仅在伤害实际结算时触发，不会对空挥触发。
- 保留 v1.7.0 的跑步动画降速、Kenney 剑气纹理、攻击粒子和风格化溅血。

## 本次 GitHub 源码研究
- https://github.com/ericrius1/FabledRevolutions
- 参考文件：src/effects/hitStop.ts、src/effects/cameraShake.ts、src/effects/weaponTrail.ts
- 采用其“真实时间推进冻结计时”和“冲击强度累积后平滑衰减”的设计思想。
- 未直接复制依赖 Three.js WebGPU / TSL 的武器拖尾实现，因为当前项目运行在 Three.js WebGL 路径；继续保持 WebGL 兼容。

## 下一步建议
1. 轻击三连招与攻击缓存。
2. 通过武器骨骼轨迹生成真正连续的动态刀光。
3. 受击击退、硬直、敌人白闪与死亡倒地。
4. 加入攻击音效，并与命中停顿同步。
5. 建立固定时间步战斗模拟，避免不同手机帧率导致判定差异。
