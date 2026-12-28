# 秘境猎宝 · Three.js WebGL2 网页试玩 v0.7

## 在线入口
https://hanyv2006.github.io/-2/

## v0.7 更新
- Three.js r180 + WebGL2 渲染
- 接入 GLTFLoader 与 SkeletonUtils
- 主角加载 Soldier.glb，播放 Idle / Walk / Run 骨骼动画；加载失败时保留程序化人物作为回退
- 怪物加载 Khronos Fox.glb，使用 Walk 动画；加载失败时保留程序化怪物作为回退
- 近战攻击增加可见的弧形挥砍特效
- 保留森林河流、实例化草丛、画质档位、移动摇杆、战斗按钮、背包、地图和本地存档

## 操作
- 左侧摇杆：移动
- 拖动场景中间：旋转镜头
- 攻击 / 技能 / 闪避 / 药水：右下方
- 背包 / 地图 / 存档 / 画质：右上方

## 模型来源与授权说明
- 主角 Soldier.glb：来自 three.js 官方仓库 examples/models/gltf/Soldier.glb。当前作为技术验证模型；正式商业发布前应进一步核实模型本身的独立授权及作者署名要求，并建议替换为明确授权的原创角色。
- 怪物 Fox.glb：来自 KhronosGroup/glTF-Sample-Assets 的 Fox 示例。模型、绑定、动画及转换涉及 CC0 与 CC-BY 4.0 授权，具体贡献者和授权见 https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/Fox 。需要署名的贡献包括模型 PixelMannen、绑定/动画 tomkranis、glTF 转换 AsoboStudio 与 scurest。
- Three.js 本身使用 MIT License。

## 技术与限制
- 模型从公开 raw GitHub 地址加载，首次加载需要网络；CDN / 网络失败会自动保留程序化几何模型。
- 当前 Fox 是狐狸示例模型，仅用于验证 GLB 骨骼动画加载流程，不代表最终怪物美术。
- Soldier 示例模型的动画包含 Idle / Walk / Run；当前攻击主要由挥砍特效表现，尚未接入专用攻击骨骼动画。
- 当前存档在本机浏览器 localStorage，不会自动云同步。
- 该版本仍是可玩原型，不是最终商业品质成品。
