# 秘境猎宝 · 横屏动作版 v2.5.0

在线入口：https://hanyv2006.github.io/-2/

## v2.5.0：主角服装动态表现
- 先检查 NoLimitNexus/game-models 的 README、角色部件清单与动画角色映射。该项目的服装部件绑定 KayKit Rig_Medium 23 骨骼，与当前 Quaternius Humanoid rig 不同；本轮不直接拼接不兼容的 skinned meshes。
- 为现有修仙披风保存基础顶点，运行时根据移动状态和时间对披风下摆进行轻量顶点形变，静止时微风摆动，移动时摆幅增大。
- 长袍视觉组增加轻微步态摆动，强化人物移动时服装的动态反馈。
- 继续保留当前人物骨架、动画 mixer、碰撞根节点和武器逻辑，避免换骨架导致角色失控。

## 本轮 GitHub 资源研究
- https://github.com/NoLimitNexus/game-models
  - README 说明 Body、hair、top、bottom、boots 等 skinned parts 共用 KayKit Rig_Medium 23-bone skeleton；roles.json 提供 Idle_A、Walking_A、Running_A、Hit_A 等动作。
  - 这些部件不与当前 Quaternius 骨架直接兼容。正确迁移需要整套替换 body + parts + rig + animations，并做武器 socket 与碰撞适配。
- 目前本轮没有下载并引入该仓库的 GLB 二进制文件；GitHub 连接只读取到文本文件，避免声称已下载未取得的二进制素材。

## 已知限制
- 当前披风是程序化顶点摆动，不是完整布料模拟或骨骼蒙皮；高速攻击时仍可能出现衣物穿插。
- 下一步优先决定是否整体迁移至 KayKit Rig_Medium，统一角色身体、长发、服装、动作和手部武器挂点；在迁移前先做独立测试页验证 GLB 骨骼和动作。
