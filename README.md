# 秘境猎宝 · Three.js WebGL2 网页试玩 v0.8

## 在线入口
https://hanyv2006.github.io/-2/

## v0.8 更新
- Three.js r180 / WebGL2，保留 GLTFLoader、Soldier.glb 主角和 Fox.glb 怪物的骨骼动画管线。
- 地图地面扩展至 420×420，森林树木、草丛和岩石分布范围同步扩大。
- 新增灵泉神龛、旅者营地、晶窟入口三处探索地标。
- 地图面板加入区域标记与玩家当前位置指示。
- 保留古门遗迹、河流、摇杆、攻击、技能、闪避、背包、画质档位和本地存档。
- 修正重复导入 SkeletonUtils 的模块声明。
- 修复神龛祭坛材质初始化顺序。

## 运行与资源说明
- 在线入口：https://hanyv2006.github.io/-2/
- GLB 模型从公开 GitHub raw 地址加载，需要网络；加载失败时保留程序化模型回退。
- Soldier 与 Fox 是动画管线验证资产，后续会替换为原创修仙风角色与异兽。
- 攻击动画目前主要通过程序化挥砍特效表现，专用攻击骨骼动画仍待制作。
- 存档保存在本机浏览器 localStorage，不会自动云同步。
- Fox 示例资产的授权及署名信息见 https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/Fox 。商业发布前需核对所有第三方模型授权。
