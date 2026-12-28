# 秘境猎宝 · Unity 独立版

当前唯一保留的引擎：Unity 6 LTS + URP + PhysX + WebGL 2。

## 已完成的工程内容
- Unity 6 项目结构与 URP/Input System 包依赖。
- 编辑器启动时自动生成横屏测试场景（地面、主角胶囊、树木、岩石、训练异兽、相机）。
- CharacterController 角色移动、重力、跳跃、跑步。
- 手机触控移动区域、右侧拖动视角、攻击/跳跃/奔跑按钮。
- MeleeCombat 使用 Physics.OverlapSphere 检测近战命中。
- SimpleDamageable 目标生命值和受击冲量接口。
- WebGL 启动页面：有 Build/MysticHunt.loader.js 时加载真实构建；没有时明确提示尚未编译。
- GitHub Actions Unity WebGL 构建工作流。

## 本地构建
1. 安装 Unity Hub 和 Unity 6 LTS，安装 WebGL Build Support。
2. Unity Hub → Add → 选择 UnityWeb 目录。
3. 等待首次导入。编辑器会生成 Assets/Scenes/Starter.unity。
4. 打开 File → Build Profiles，选择 WebGL，确认 Starter 场景已勾选。
5. Build 到 UnityWeb/Build。
6. 把 Build 文件提交到仓库，或配置独立静态托管发布该目录。

## GitHub Actions 构建
在仓库 Settings → Secrets and variables → Actions 添加 UNITY_LICENSE（Unity Personal/Pro 对应的有效许可证内容）。然后在 Actions 手动运行 Build Unity WebGL。当前工作流没有许可证时会跳过真正编译，不会伪报成功。

## 试玩入口
https://hanyv2006.github.io/-2/UnityWeb/
只有在 Unity WebGL 构建产物发布到 UnityWeb/Build/ 后，入口才会启动真实游戏。当前仓库仍未包含已编译的 .wasm/.data 文件，因此不能声称已可玩。

## 版本
Unity 独立版：v0.1.0
