# 秘境猎宝 · Unreal Engine 5 Pixel Streaming
独立 UE5 C++ 工程骨架。目标：UE5 在云端 GPU 主机运行，手机浏览器通过 Pixel Streaming 操作。

## 技术基线
- Unreal Engine 5.5+（建议使用项目团队可安装的稳定版本）
- Chaos Physics
- Enhanced Input
- Niagara
- Pixel Streaming 插件/独立 Signalling & Web Server
- 云端 Windows/Linux GPU 实例（需自行提供/配置）

## 启动
用 Unreal Engine 打开 MysticHuntUE.uproject，生成 IDE 工程文件并编译 MysticHuntUE 模块。启用 PixelStreaming、PixelStreamingServers（按 UE 版本插件结构为准），启动游戏时配置 Signalling Server 地址。将 Signalling/Web 服务部署在具备公网 HTTPS/WSS 的服务器上，并准备 GPU 主机。

## 重要限制
仓库源码不等于已部署的云游戏。Pixel Streaming 需要持续运行的 GPU 实例、信令服务、TURN/STUN/网络端口和带宽；本仓库不包含云主机、密钥或付费服务。当前是可继续开发的 UE5 C++ 工程骨架，需在 Unreal Editor 中编译、打包与验收。
