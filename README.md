# 秘境猎宝 · 在线试玩

这是《秘境猎宝》的网页端正式入口原型。

## 在线运行
启用 GitHub Pages 后访问：
https://hanyv2006.github.io/-2/

## 当前原型功能
- 横屏优先的触屏操作
- 左侧虚拟摇杆移动
- 右侧攻击、技能、闪避、药水
- 简易敌人追击与近战命中
- 背包、地图坐标面板
- localStorage 本地存档

## 部署
仓库已加入 GitHub Actions 工作流：`.github/workflows/pages.yml`。
请在 GitHub 仓库 Settings → Pages → Build and deployment 中，将 Source 设为 **GitHub Actions**。首次启用后，Actions 会自动发布网页。

## GPT 辅助入口
在 ChatGPT 中打开本项目对话，可继续进行玩法设计、问题排查、版本规划和更新协助。网页端与 GPT 对话暂未建立自动双向存档同步；当前存档保存在玩家设备浏览器。

## 技术说明
当前是轻量 Canvas 2D 可玩原型，用于验证网页部署和触屏交互，不应误认为已经完成 v8.3 的 GLB 骨骼动画接入。后续会逐步迁移为完整 WebGL/glTF 3D 主程序。
