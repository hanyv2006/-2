# 秘境猎宝 · Unity WebGL
独立 Unity 工程目录。目标：手机/桌面浏览器直接游玩。

## 技术基线
- Unity 6 LTS（建议安装当前最新 6000.x LTS）
- Universal Render Pipeline (URP)，优先移动端兼容
- PhysX（Unity 内置 3D Physics）
- Input System（触屏摇杆/触控按钮）
- WebGL 2.0，移动端纹理压缩与内存预算

## 工程导入
使用 Unity Hub 打开本目录（Assets/ 与 Packages/ 所在目录）。首次导入后在 Build Settings 选择 WebGL，Player Settings 设置横屏、WebGL 2、压缩格式与内存，再构建到 Builds/WebGL。

## 当前阶段
这是可导入的源码骨架，不是已编译的 WebGL build。需要 Unity Editor 执行导入和构建，之后将 Build 输出部署到 GitHub Pages 或静态主机。
