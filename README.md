<div align="center">

<img src="assets/manager.png" width="88" alt="AgentVeil" />

# AgentVeil（智帷浏览器）

**专为 AI Agent 与自动化场景打造的隐身多环境浏览器**

基于 **Chromium 153** 最新内核 · 原生 **MCP 协议（stdio / 局域网 HTTP）** · 多环境指纹隔离 · 局域网多机协作

[立即下载 v2.5.2](https://github.com/a17339529088/agentveil/releases/tag/v2.5.2) · [快速上手](docs/quick-start.md) · [Linux 伪装 Win11 一键套件](docs/linux-win11-spoof-guide.md) · [指纹满绿指南](docs/all-green-guide.md) · [Linux KVM Win11 方案](docs/LINUX_WIN11_KVM_DEPLOY.md) · [Linux 部署指南](docs/linux-deploy.md) · [Android 指南](docs/android-guide.md) · [独立内核对接](docs/kernel-cli.md) · [API & MCP 接入](docs/api-and-mcp.md) · [常见问题](docs/faq.md) · [加入 QQ 交流群](https://qm.qq.com/q/fYVnZzDIuO)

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
- **60fps AI 视觉伴随与防人工抢占物理锁（`v2.5.0` 全新升级）**：内核原生渲染 60fps Spring-Lerp 矢量 AI 指针、点击涟漪、呼吸柔光边框与顶部磨砂 HUD；AI 操作期间自动开启 15s 连续物理输入防抢占锁（按 `Esc` 瞬时解锁并附带 4s 人工接管宽限期），搭配平滑贝塞尔曲线移动与惯性滚轮滚动，观感丝滑自然且零 JS/DOM 注入。
- **常驻 CDP 长连接池与事件驱动提速（`v2.5.0` 全新升级）**：管理器全面升级为每环境常驻 CDP WebSocket 长连接 + Target 会话缓存，结合 `Page.loadEventFired` 事件驱动等待、紧凑语义快照（`?compact=1`）与融合批量指令（`return_snapshot`），快照耗时压至 1 秒内，大幅减少 AI 往返延迟。
- **分组单窗口闭环与智能标签管理（`v2.5.0` 全新升级）**：共享底座按分组精准清理启动占位空窗（开 N 个环境 = 恰好 N 个可见窗口），并实时监听手工点 `×` 关窗自动回收环境与底座进程；支持前台 `Page.bringToFront` + 首标签页自动接管、URL 智能去重与标签上限控制、Watch Mode 高危护栏、Live View 动作时间线/中途纠偏与一键导入本地 Chrome 配置。
- **多环境体验与兼容性持续升级（`v2.5.1` 更新）**：优化多环境指纹一致性、字体显示效果与硬件配置自动分配；管理器新增智能输入模式与外部配置幂等导入，提升 AI 自动化与日常多开使用体验。
- **无头全景任务视图墙与零弹窗接管（`v2.5.2` 全新升级）**：管理器顶部新增独立 **「⊞ 全景墙」**（Windows 11 风格任务视图 + 沉浸壁纸模式 + `⚡ 实时模式` + AI/人工接管筛选），点击窗口直接在页内展开低延迟实时观察与人工接管（支持流畅/标准/高清热切换、多标签自动同步、原生中英文输入法与 `Ctrl+V` 粘贴；Web 端支持 WebRTC H.264 硬件推流与无卡回退）；Linux 无头运营彻底告别 VNC/Xvfb；新增多开原生缩放、屏幕网格自动推荐、AI 接管不设默认超时与代理多格式自动识别。

---

## 下载与校验（最新版 `v2.5.2`）

所有正式交付包均托管在 GitHub Releases（最新版见 [Releases (`v2.5.2`)](https://github.com/a17339529088/agentveil/releases/tag/v2.5.2)）：

| 交付包 | 适用平台与场景 | 大小 | SHA256 |
| :--- | :--- | :---: | :--- |
| **Windows 一键安装包（`v2.5.2`）**<br>`CloakBrowserManager-Go-Setup-v2.5.2.exe` | **Windows 新老用户首选（内置管理器 + Chromium 153 内核）**。双击下一步一键安装并创建桌面快捷方式，老版本直接覆盖安装无损保留所有 Profile、代理与 Cookie | 260 MB | `f0df3af0bd79f1c9bb9488d63ad7612df57d82d52171ab4bf15c61e34f85f555` |
| **Windows 绿色免安装整合包（`v2.5.2`）**<br>`CloakBrowserManager-Go-v2.5.2-win64-portable.zip` | **Windows 绿色版（内置管理器 + Chromium 153 内核）**。解压后直接双击 `CloakBrowserManager-Go.exe` 启动，免安装、可放任意目录或 U 盘 | 297 MB | `dfca60ec69a0e52e2121f4f9dc623a7bdccf77ce128532ea0e43989499ea86bb` |
| **Windows 独立内核包（`v2.5.2`）**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.5.2-win64.zip` | **Windows 推荐（v2.5.2）**。无头模式几何与窗口表现全面贴合真桌面，优化实时画面流畅度，完整保留 60fps 视觉指针与物理防抢占锁 | 285 MB | `581a6fb948508496c9fffe163434683849db28687e7092e97b6005f4bd93d0bc` |
| **Linux x64 独立内核包（`v2.5.2`）**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.5.2-linux-x64.tar.gz` | **Linux x86_64 推荐（v2.5.2）**。同步无头桌面一致化与实时流提速，日常无头运营免 VNC / Xvfb，适配桌面与无卡云服务器 | 175 MB | `adaa7cd8a864751cecdc31250f6031a259e4abdb70879aa4c1a0afe1af387809` |
| **Linux ARM64 独立内核包（`v2.5.2`）**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.5.2-linux-arm64.tar.gz` | **Linux ARM64 推荐（v2.5.2）**。同步无头桌面一致化与实时流提速，日常无头运营免 VNC / Xvfb，适配 ARM64 桌面与无卡云服务器 | 178 MB | `76c65f4527fac1e9a2db2f8bff9bb2a3f8458f548960775c94c453d201cc104e` |
| **Windows 管理器程序（`v2.5.2`）**<br>`CloakBrowserManager-Go-v2.5.2-win64.exe` | **Windows 管理器推荐（v2.5.2）**。新增无头全景任务视图墙、页内零弹窗接管、多开原生缩放与网格推荐、代理多格式识别 | 30 MB | `b1db0b8e99bfea408d8546cb12b8ed656bd0f1fba28ae544434b4d3f7d33dd00` |
| **Linux x64 管理器二进制（`v2.5.2`）**<br>`CloakBrowserManager-Go-v2.5.2-linux-amd64` | **Linux x86_64 管理器推荐（v2.5.2）**。内置全景墙 + WebRTC H.264 接管与全量 `v2.5.2` 功能 | 21 MB | `d2b5a4b5a70138cbb93f6ca0d0ce111ac33ccf92629f2a911f7ce5b25a7ec834` |
| **Linux ARM64 管理器二进制（`v2.5.2`）**<br>`CloakBrowserManager-Go-v2.5.2-linux-arm64` | **Linux ARM64 管理器推荐（v2.5.2）**。内置全景墙 + WebRTC H.264 接管与全量 `v2.5.2` 功能 | 20 MB | `6f91cc2ba10bad4f339ce0123c7f65d1c116ec39c15e908dcccfd79362edc9ac` |

> **说明**：
> - **Windows 部署与升级**：新建目录（如 `D:\AgentVeil\`），将 `CloakBrowserManager-Go-v2.5.2-win64.exe` 放入目录并重命名为 `CloakBrowserManager-Go.exe`，将 `CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.5.2-win64.zip` 解压到同级 `browser\` 目录即可直接双击启动（老版本覆盖前先关闭运行中的浏览器与管理器，已有 Profile、代理池、Cookie 与授权状态全部无损保留）。
> - **共享底座省内存与单窗口闭环**：支持共享底座模式（最多 10 个独立指纹环境共用 1 个 Chromium 底座，实测 3 环境内存降幅可达 65%~72%），`v2.5.0` 已实现按分组精准关闭底座占位空窗（开 N 个环境 = 恰好 N 个可见窗口）与手工点 `×` 关窗自动回收环境状态和底座进程。
> - **防泄露与云电脑适配说明**：默认启用 `webrtc_mode: "proxy"`（自动匹配代理出口 IP 并保留 TURN 音视频中继）、SOCKS 代理自动防 DNS 泄露、以及 `enable_fp_noise: "canvas,audio"`（Canvas / WebGL / Audio 按环境 Seed 独立隔离）。**一键推荐配置**会根据宿主机硬件自动选择最稳方案（物理机优先 `host`，无独显云电脑/VM 自动 `free` 并启用图形渲染与 WebGPU 兜底）。

Windows PowerShell 校验示例：

```powershell
Get-FileHash .\CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.5.2-win64.zip -Algorithm SHA256
```

---

## 3 分钟上手：管理器怎么用起来

### 1. Windows 桌面端（开箱即用）
1. **安装或升级**：
   - **一键安装包（推荐）**：下载运行 `CloakBrowserManager-Go-Setup-v2.5.2.exe`（已内置管理器 + Chromium 153 内核），下一步即可完成安装；老版本直接覆盖安装即可无损保留所有数据；
   - **绿色免安装版**：下载 `CloakBrowserManager-Go-v2.5.2-win64-portable.zip` 解压后直接双击 `CloakBrowserManager-Go.exe` 启动。
2. **启动并创建环境**：双击打开管理器 → 点击 **「新建 Profile」**（或点击 **「从本地 Chrome 导入」** 一键迁移已有账号/Cookie）→ 可直接点 **「一键推荐配置」** 自动适配本机显卡/云电脑参数 → 按需填写代理 → 点击 **「启动」**。
   - 如需同时开多个环境省内存，在编辑页勾选 **共享底座（`shared_context`）**，开几个环境就只弹几个窗口，手工关窗自动回收。
3. **接入 AI 客户端（MCP 一键接管）**：
   - 在管理器左侧进入 **「Agent 与 CDP」**，复制本机或局域网 MCP 地址（默认 `http://127.0.0.1:18817/mcp`）；
   - 填入 Cursor / Claude Desktop / Antigravity / OpenClaw 的 MCP 配置即可直接让 AI 操作浏览器；
   - AI 运行时浏览器窗口自动前置并直接操作第 1 个标签页，带 60fps 矢量指针、柔光边框与物理防抢占锁；**人工随时按 `Esc` 即可立刻解锁接管**，也可以在 **Live View** 里开启 **Watch Mode 高危护栏** 或随时中途插话纠偏。
   - **进阶提速（推荐，快 3~5 倍且模型自选）**：MCP 内置了专职短上下文浏览器子 Agent 模板（管理器不内置 AI、不收 API Key）。首次让 AI 操控浏览器时，AI 会按 MCP 指令自动通过 `system_manage(action="subagent_template")` 或 MCP Prompt `install_browser_subagent` 安装到你的客户端（Antigravity / Claude Code / Cursor），由你自选快模型（如 `flash` / `haiku`）配合 `return_snapshot: true` + `browser_batch` 极速执行；也可以在管理器界面点击 **「复制专职浏览器子 Agent」** 手动复制。

### 2. Linux 服务器端（VPS / Docker / WSL2）
1. **下载管理器与内核并解压**：
   ```bash
   mkdir -p ~/agentveil/browser
   tar -xzf CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.5.2-linux-x64.tar.gz -C ~/agentveil/browser
   chmod +x CloakBrowserManager-Go-v2.5.2-linux-amd64
   ```
2. **启动管理器（默认监听 `18817` 端口，带 Web 控制台 + 全景墙 + MCP 服务）**：
   ```bash
   ./CloakBrowserManager-Go-v2.5.2-linux-amd64 --browser-dir ~/agentveil/browser --listen 0.0.0.0:18817
   ```
3. **打开 Web 控制台并接入 AI（日常无头运营免 VNC / Xvfb）**：
   - 浏览器访问 `http://<服务器IP>:18817` 即可在网页里创建/管理环境、配置代理池、查看 Live View 实时画面；
   - AI 客户端直接配置 `http://<服务器IP>:18817/mcp` 即可远程操控 Linux 浏览器（如需 Linux 伪装 Win11 满绿，配合 [Linux 伪装 Win11 一键教程](docs/linux-win11-spoof-guide.md) 30 秒配好字体即可）。

### 3. 进阶对接
- **Playwright / Puppeteer / 独立内核直连**：阅读 [独立内核对接指南](docs/kernel-cli.md)
- **REST API / MCP 全部工具与参数说明**：阅读 [API & MCP 对接指南](docs/api-and-mcp.md)

---

## 文档导航

- [安装与快速上手（Quick Start）](docs/quick-start.md)
- [Linux 伪装 Windows 11 一键部署与全套依赖教程](docs/linux-win11-spoof-guide.md)（字体包与套件永久托管于 [`assets`](https://github.com/a17339529088/agentveil/releases/tag/assets)）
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
