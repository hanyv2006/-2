# 秘境猎宝 · 横屏动作版 v1.7.0

在线入口：https://hanyv2006.github.io/-2/

## v1.7.0 更新
- 降低跑步循环频率：程序化腿部摆动频率下调、幅度从 0.48 降至 0.34；跑步骨骼动画 timeScale 调整至 0.66，走路调整至 0.82，并增加动作交叉淡入。
- 接入 Kenney Particle Pack 来源的 slash_02、spark_04、star_07 透明粒子纹理（通过公开 GitHub 镜像加载）。
- 普通攻击加入纹理剑气、增强命中火花和目标命中闪光。
- 怪物受击加入风格化红色粒子溅射和短暂地面痕迹；重击粒子数量更高。
- 版本号更新为 v1.7.0，主界面/战斗 HUD/右下角版本标识保持同步。

## 本轮使用的公开资源
- Kenney Particle Pack，CC0 1.0：https://kenney.nl/assets/particle-pack
- 可复核纹理镜像及来源说明：https://github.com/euuuuuuan/hollowmere-public/blob/main/public/textures/fx/PROVENANCE.md
- 具体文件：slash_02.png、spark_04.png、star_07.png。

## 下一步建议
- 建立完整的攻击动作状态机：轻击三连、重击蓄力、闪避取消、受击硬直。
- 对齐攻击判定帧与命中停顿（hit-stop），加入镜头震动和音效层次。
- 优化移动动画的根骨骼速度与角色移动速度同步，检查不同帧率下的动作频率。
- 将 VFX 纹理下载并纳入仓库本地 assets，避免运行时依赖第三方镜像。
