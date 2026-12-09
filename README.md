<div align="center">

<img src="assets/manager.png" width="88" alt="AgentVeil" />

# AgentVeil（智帷浏览器）

**专为 AI Agent 与自动化场景打造的隐身多环境浏览器**

基于 **Chromium 153** 最新内核 · 原生 **MCP 协议（stdio / 局域网 HTTP）** · 多环境指纹隔离 · 局域网多机协作

[立即下载 v2.2.9](https://github.com/a17339529088/agentveil/releases/tag/v2.2.9) · [快速上手](docs/quick-start.md) · [Linux & Docker 部署](docs/linux-deploy.md) · [Android 指南](docs/android-guide.md) · [独立内核对接](docs/kernel-cli.md) · [API & MCP 接入](docs/api-and-mcp.md) · [常见问题](docs/faq.md) · [加入 QQ 交流群](https://qm.qq.com/q/fYVnZzDIuO)

</div>

---

## 核心特性

- **最新 Chromium 153 内核**：紧跟主流 Chrome 版本线，完整支持现代 Web API、音视频编解码与 Widevine，内置 Google 网络语音，显著降低版本过旧带来的风控风险。
- **原生 AI MCP 支持（极省 Token）**：管理器内置标准 MCP Server，支持本机 **stdio** 与局域网 **Streamable HTTP（`/mcp`）** 两种模式，可直接接入 Cursor、Claude Desktop、Antigravity、OpenClaw 等主流 AI 客户端。
- **多环境独立隔离**：每个 Profile 拥有独立的缓存目录、Cookie、代理、设备指纹、窗口缩放与平铺布局，支持一键冻结页面与人工接管。
- **自动化友好**：完整支持 CDP（Chrome DevTools Protocol）、Playwright 与 Puppeteer 直连，同时提供局域网多网卡按需暴露与 Bearer Token 鉴权。
- **开箱即用**：提供 Windows 一键安装包、管理器绿色便携包与独立 Chromium 153 内核包，满足桌面运营与无界面/自动化集成两种需求。

---

## 下载与校验（v2.2.9 · Windows x64）

所有正式交付包均托管在 [GitHub Releases (`v2.2.9`)](https://github.com/a17339529088/agentveil/releases/tag/v2.2.9)：

| 交付包 | 适用场景 | 大小 | SHA256 |
| :--- | :--- | :---: | :--- |
| **一键安装包**<br>`CloakBrowserManager-Go-Setup-v2.2.9-win64.exe` | **推荐**。包含管理器 + Chromium 153 内核，双击安装即用（支持直接覆盖升级旧版 `v2.1.0` / `v2.2.x`，保留全部环境与代理配置） | 323.2 MB | `e30a7eea9b8c44a4dc94a2450042d6a75bcc5af81ca27bca55b36aa57b3eeeb3` |
| **管理器绿色包**<br>`CloakBrowserManager-Go-Manager-v2.2.9-win64.zip` | 免安装解压即用（适合已有内核或自定义目录部署） | 85.9 MB | `6bee380f5932dfe2d6e08203d2bca4d304ae5100b7e7b09d0857450fe7c53065` |
| **独立内核包**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.2.9-win64.zip` | 仅需 Chromium 153.0.8010.27 内核，用于自有调度器/自动化框架对接 | 218.7 MB | `5e26f5d4cfbce6b4d1649454937d5a285b99ea8ce9070acdfc55de17ccb56d48` |

> **说明**：安装 `v2.2.9` 一键安装包时会自动识别并平滑覆盖旧版本，已创建的 Profile、代理池、Cookie 与授权状态均完整保留。

Windows PowerShell 校验示例：

```powershell
Get-FileHash .\CloakBrowserManager-Go-Setup-v2.2.9-win64.exe -Algorithm SHA256
```

---

## 3 步快速开始

1. **安装**：从 [Releases v2.2.9](https://github.com/a17339529088/agentveil/releases/tag/v2.2.9) 下载一键安装包并完成安装。
2. **创建并启动环境**：打开管理器，新建 Profile（可按需配置代理、系统环境、分辨率与缩放），点击**启动**。
3. **接入自动化或 AI**：
   - 接入 **Playwright / Puppeteer**：阅读 [独立内核对接指南](docs/kernel-cli.md)
   - 接入 **AI Agent（MCP / REST API）**：阅读 [API & MCP 对接指南](docs/api-and-mcp.md)

---

## 文档导航

- [安装与快速上手（Quick Start）](docs/quick-start.md)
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
