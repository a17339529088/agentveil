<div align="center">

<img src="assets/manager.png" width="88" alt="AgentVeil" />

# AgentVeil（智帷浏览器）

**专为 AI Agent 与自动化场景打造的隐身多环境浏览器**

基于 **Chromium 153** 最新内核 · 原生 **MCP 协议（stdio / 局域网 HTTP）** · 多环境指纹隔离 · 局域网多机协作

[立即下载 v2.4.3](https://github.com/a17339529088/agentveil/releases/tag/v2.4.3) · [快速上手](docs/quick-start.md) · [Linux 伪装 Win11 一键套件](docs/linux-win11-spoof-guide.md) · [指纹满绿指南](docs/all-green-guide.md) · [Linux KVM Win11 方案](docs/LINUX_WIN11_KVM_DEPLOY.md) · [Linux 部署指南](docs/linux-deploy.md) · [Android 指南](docs/android-guide.md) · [独立内核对接](docs/kernel-cli.md) · [API & MCP 接入](docs/api-and-mcp.md) · [常见问题](docs/faq.md) · [加入 QQ 交流群](https://qm.qq.com/q/fYVnZzDIuO)

</div>

---

## 核心特性

- **最新 Chromium 153 内核**：紧跟主流 Chrome 版本线，完整支持现代 Web API、音视频编解码与 Widevine，内置 Google 网络语音，显著降低版本过旧带来的风控风险。
- **跨平台开箱即用（Windows / Linux / Docker）**：提供 Windows 一键安装包、Linux 独立内核与多架构 Docker 离线镜像（支持无显卡云服务器直接运行），满足桌面运营与云端集群部署需求。
- **原生 AI MCP 支持（极省 Token）**：管理器内置标准 MCP Server，支持本机 **stdio** 与局域网/公网 **Streamable HTTP（`/mcp`）** 两种模式，可直接接入 Cursor、Claude Desktop、Antigravity、OpenClaw 等主流 AI 客户端。
- **更真实的交互体验**：支持更自然的鼠标与键盘自动化交互，以及跨 iframe 的可视化光标提示，便于人工观察与随时接管。
- **多环境独立隔离**：每个 Profile 拥有独立的缓存目录、Cookie、代理、设备环境、窗口缩放与平铺布局，支持一键冻结页面与人工接管。
- **WebRTC / DNS 防泄露与核心指纹隔离**：默认开启 WebRTC 防泄露（Windows 支持配置代理后自动匹配代理出口公网 IP，同时保留 TURN 中继兼容真实音视频通话）、SOCKS5/SOCKS4 代理自动防本地 DNS 泄露，以及默认 `canvas,audio` 确定性哈希隔离。
- **云电脑 / 无独显环境开箱适配（`v2.3.2` 全面升级）**：管理器采用物理显卡厂商白名单精准识别宿主机硬件（全面兼容天翼云、阿里云无影、华为云桌面、VMware 等各类无独显云电脑/VM），自动应用最稳推荐方案并启用图形渲染与 WebGPU 适配器一致性支持，零手动参数即可通过虚拟机与篡改检测。
- **跨会话平滑鼠标轨迹（`v2.3.2` 修复）**：按标签页持久化自动化鼠标停驻坐标，彻底解决多次 MCP 操作、脚本重连或跨 iframe 切换时鼠标先跳回旧位置再移动的问题。

---

## 下载与校验（最新版 `v2.4.3`）

所有正式交付包均托管在 GitHub Releases（最新版见 [Releases (`v2.4.3`)](https://github.com/a17339529088/agentveil/releases/tag/v2.4.3)，Windows 安装包与 ARM64 独立内核同步保留在 [v2.4.2](https://github.com/a17339529088/agentveil/releases/tag/v2.4.2)）：

| 交付包 | 适用平台与场景 | 大小 | SHA256 |
| :--- | :--- | :---: | :--- |
| **Windows 独立内核包（`v2.4.3`）**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.4.3-win64.zip` | **Windows 推荐（v2.4.3 精选稳版）**。保留 `v2.4.3` 无卡 SwiftShader WebGPU LUID/DiscreteGPU/16384/去 ASTC、`failIfMajorPerformanceCaveat`、HLSL、`v2.4.0` 多开隐身信号与共享底座省内存，且 Windows 保持原生 `MediaCapabilities` 行为（不含 `v2.4.1` 扩展过滤） | 286 MB | `dd086fb2d6e28853980efc861e9521d478527cfdada10689c867cf5afbb1478c` |
| **Linux x64 独立内核包（`v2.4.3`）**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.4.3-linux-x64.tar.gz` | **Linux x86_64 推荐（v2.4.3）**。集成 WebGL 6/6 D3D11 对齐、WebGPU 桌面显卡对齐、HLSL、CSS 系统色/字体、Win11 键盘布局哈希与 SAPI 语音（无卡 `virtual_machine: false`） | 203 MB | `41b54f178aa17452d86e45468991db812bb87381e7a0b24f94118ada9d399567` |
| **Linux x64 管理器二进制（`v2.4.3`）**<br>`CloakBrowserManager-Go-v2.4.3-linux-amd64` | Linux x86_64 裸机无桌面管理器（v2.4.3，自动附带无卡 WebGPU SwiftShader 兜底参数与共享底座插件分组隔离） | 17 MB | `d1e3672ed4834fbd1c497537d642dad948ec3889ff79915b774c37d0bc8a3289` |
| **Linux 伪装 Win11 一键全套依赖包（`v2.4.3`）**<br>`AgentVeil-Linux-Win11-Spoof-Kit-v2.4.3.tar.gz` | **Linux 伪装 Windows 11 推荐（VPS/Docker/WSL2/Colab 通用）**。内置 140 个物理机 Win11 完整字体、`win11-fonts.conf` 字体强隔离模板、一键安装脚本 `setup-linux-win11-spoof.sh` 与独立内核启动脚本 `launch-win11-kernel.sh`；详见 [Linux 伪装 Win11 一键教程](docs/linux-win11-spoof-guide.md) | 66 MB | `e6624cc841b875d36417f4f040ee767fe8696b81b50a29ca4a86ecb488360508` |
| **Linux ARM64 管理器二进制（`v2.4.3`）**<br>`CloakBrowserManager-Go-v2.4.3-linux-arm64` | Linux ARM64 裸机无桌面管理器（v2.4.3，自动附带无卡 WebGPU SwiftShader 兜底参数与共享底座插件分组隔离） | 16 MB | `58600bd6f2b6e3ec8ce9f7af7c53fc552c11fad929b21530ee8f600ae92da6bb` |
| **Windows 一键安装包（`v2.4.2`）**<br>`CloakBrowserManager-Go-Setup-v2.4.2-win64.exe` | Windows 桌面一键安装包（可先装此包，再用上方 `v2.4.3` Windows 独立内核覆盖 `browser/` 目录） | 344 MB | `6c04701c192a33c56552dd0a6b3237ba8c22fa4f884b89c54cc8b4ef8394ef81` |
| **Windows 管理器绿色包（`v2.4.2`）**<br>`CloakBrowserManager-Go-Manager-v2.4.2-win64.zip` | Windows 免安装解压即用（适合搭配 `v2.4.3` 独立内核在 KVM / 物理机自定义部署） | 169 MB | `2280f6046aa6097696abe9e725c8cb86b2ca4c693cb36b7d3b82a4f1348b0f44` |
| **Linux ARM64 独立内核包（`v2.4.2`）**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.4.2-linux-arm64.tar.gz` | Linux ARM64 Chromium 153.0.8010.27 独立内核 | 181 MB | `4372c96bf8a68caffaa163af60826fd2d5d63c741b9301247f9709c28f776671` |
| **Windows 11 核心字体包（Linux 字体隔离用）**<br>`av_win11_core_fonts.zip` | 真实物理机 Windows 11 提取的核心字体，供 Linux 运行 Windows 画像隔离使用；详见 [指纹满绿指南](docs/all-green-guide.md) | 69 MB | `3676c846c00e59c443e77461570a63c095fb559cb2c496367df5dc7ab538e6b6` |

> **说明**：
> - 安装 `v2.4.2` Windows 一键安装包时会自动识别并平滑覆盖旧版本，已创建的 Profile、代理池、Cookie 与授权状态均完整保留（覆盖前请先关闭运行中的浏览器与管理器）。
> - **`v2.4.2` 共享底座省内存与全平台对齐**：新增共享底座模式（最多 10 个独立指纹环境共用 1 个 Chromium 底座，实测 3 环境内存降幅可达 65%~72%），自动桥接 Cookie 与 `localStorage` 双持久化，支持同插件组共用底座并自动启用分身（`split`）私有隔离，单 Profile 编辑页与全局「资源与省内存」面板均可按需切换；同时新增流式大文件上传与 MCP `browser_stage_upload` 工具。
> - **防泄露与云电脑适配说明**：默认启用 `webrtc_mode: "proxy"`（自动匹配代理出口 IP 并保留 TURN 音视频中继）、SOCKS 代理自动防 DNS 泄露、以及 `enable_fp_noise: "canvas,audio"`（Canvas / WebGL / Audio 按环境 Seed 独立隔离）。**一键推荐配置**会根据宿主机硬件自动选择最稳方案（物理机优先 `host`，无独显云电脑/VM 自动 `free` 并启用图形渲染与 WebGPU 兜底）。

Windows PowerShell 校验示例：

```powershell
Get-FileHash .\CloakBrowserManager-Go-Setup-v2.4.2-win64.exe -Algorithm SHA256
```

---

## 3 步快速开始

1. **安装**：从 [Releases v2.4.2](https://github.com/a17339529088/agentveil/releases/tag/v2.4.2) 下载对应平台安装包并完成部署（Linux 详见 [Linux 部署与 CDP 排查指南](docs/linux-deploy.md)）。
2. **创建并启动环境**：打开管理器，新建 Profile（可按需配置代理、系统环境、分辨率与缩放），点击**启动**。
3. **接入自动化或 AI**：
   - 接入 **Playwright / Puppeteer**：阅读 [独立内核对接指南](docs/kernel-cli.md)
   - 接入 **AI Agent（MCP / REST API）**：阅读 [API & MCP 对接指南](docs/api-and-mcp.md)

---

## 文档导航

- [安装与快速上手（Quick Start）](docs/quick-start.md)
- [Linux 伪装 Windows 11 一键部署与全套依赖教程（v2.4.3）](docs/linux-win11-spoof-guide.md)
- [指纹满绿实战指南（Linux / Windows / 字体包配置）](docs/all-green-guide.md)
- [Linux 服务器与多架构 Docker 部署指南（x86_64 & ARM64）](docs/linux-deploy.md)
- [Android 端使用与激活指南（ARM64）](docs/android-guide.md)
- [独立内核 CLI 与 Playwright / Puppeteer 对接](docs/kernel-cli.md)
- [管理器 REST API 与 AI MCP 接入指南](docs/api-and-mcp.md)
- [常见问题与更新日志（FAQ & Changelog）](docs/faq.md)

---

## 交流群与试用授权

本仓库仅用于公开发布安装包与对外对接文档（只读）。

如需**技术交流、获取试用授权、企业批量部署或定制支持**，欢迎加入官方交流群：

- **QQ 交流群【指纹】**：[点击直接加入群聊](https://qm.qq.com/q/fYVnZzDIuO)（`https://qm.qq.com/q/fYVnZzDIuO`）

---

## 免责声明（Disclaimer）

> **请在使用本软件及本仓库提供的任何二进制包、脚本或文档前仔细阅读以下条款，一旦下载、安装或运行本软件，即视为您已充分理解并同意全部内容：**

1. **按“现状”提供（AS-IS）**：本软件及其相关文档按“现状”提供，开发者不对软件的适用性、稳定性、持续可用性、无缺陷性或针对任何特定用途的适配性作任何明示或默示的担保。
2. **仅限合法合规用途**：本软件仅面向开发者、测试人员与研究人员，用于**合法授权的自动化测试、前端研发调试、多环境隔离验证及 AI Agent 交互研究**。严禁将本软件用于任何违反所在国家/地区法律法规、违反第三方平台服务条款或侵犯他人合法权益的用途。
3. **风险自担与责任豁免**：因使用或无法使用本软件所导致的任何直接、间接、偶然、特殊或后果性损失（包括但不限于**账号受限/封禁、数据丢失、业务中断、利润损失、第三方索赔或合规风险**），均由使用者自行承担全部责任，开发者不承担任何形式的法律或经济赔偿责任。
4. **第三方组件与网站责任**：本软件涉及的第三方网站、代理服务、开源组件或网络环境均由对应提供方负责，开发者不对任何第三方服务的可用性、安全性或规则变更负责。
