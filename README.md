<div align="center">

<img src="assets/manager.png" width="88" alt="AgentVeil" />

# AgentVeil（智帷浏览器）

**专为 AI Agent 与自动化场景打造的隐身多环境浏览器**

基于 **Chromium 153** 最新内核 · 原生 **MCP 协议（stdio / 局域网 HTTP）** · 多环境指纹隔离 · 局域网多机协作

[立即下载 v2.2.2](https://github.com/a17339529088/agentveil/releases/tag/v2.2.2) · [快速上手](docs/quick-start.md) · [独立内核对接](docs/kernel-cli.md) · [API & MCP 接入](docs/api-and-mcp.md) · [常见问题](docs/faq.md) · [加入 QQ 交流群](https://qm.qq.com/q/fYVnZzDIuO)

</div>

---

## 核心特性

- **最新 Chromium 153 内核**：紧跟主流 Chrome 版本线，完整支持现代 Web API、音视频编解码与 Widevine，内置 Google 网络语音，显著降低版本过旧带来的风控风险。
- **原生 AI MCP 支持（极省 Token）**：管理器内置标准 MCP Server，支持本机 **stdio** 与局域网 **Streamable HTTP（`/mcp`）** 两种模式，可直接接入 Cursor、Claude Desktop、Antigravity、OpenClaw 等主流 AI 客户端。
- **多环境独立隔离**：每个 Profile 拥有独立的缓存目录、Cookie、代理、设备指纹、窗口缩放与平铺布局，支持一键冻结页面与人工接管。
- **自动化友好**：完整支持 CDP（Chrome DevTools Protocol）、Playwright 与 Puppeteer 直连，同时提供局域网多网卡按需暴露与 Bearer Token 鉴权。
- **开箱即用**：提供 Windows 一键安装包、管理器绿色便携包与独立 Chromium 153 内核包，满足桌面运营与无界面/自动化集成两种需求。

---

## 下载与校验（v2.2.2 · Windows x64）

所有正式交付包均托管在 [GitHub Releases (`v2.2.2`)](https://github.com/a17339529088/agentveil/releases/tag/v2.2.2)：

| 交付包 | 适用场景 | 大小 | SHA256 |
| :--- | :--- | :---: | :--- |
| **一键安装包**<br>`CloakBrowserManager-Go-Setup-v2.2.2-win64.exe` | **推荐**。包含管理器 + Chromium 153 内核，双击安装即用（支持直接覆盖升级旧版 `v2.1.0` / `v2.2.0` / `v2.2.1`，保留全部环境与代理配置） | 339 MB | `e0ab2af9c3de84f6323965e0c714d3dba603c1809485ee6637a3e12b04e3e0ab` |
| **管理器绿色包**<br>`CloakBrowserManager-Go-Manager-v2.2.2-win64.zip` | 免安装解压即用（适合已有内核或自定义目录部署） | 90 MB | `0f156118618fe74ceffd07a58fb48bb2ec7ac8788bd851de39e2f46427a970d4` |
| **独立内核包**<br>`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.2.2-win64.zip` | 仅需 Chromium 153.0.8010.27 内核，用于自有调度器/自动化框架对接 | 229 MB | `dc41c9339137fc4bc43bfb0565c0e6449a7b2fab7bbf833ee689d99dafa2336b` |

> **说明**：安装 `v2.2.2` 一键安装包时会自动识别并平滑覆盖旧版本，已创建的 Profile、代理池、Cookie 与授权状态均完整保留。

Windows PowerShell 校验示例：

```powershell
Get-FileHash .\CloakBrowserManager-Go-Setup-v2.2.2-win64.exe -Algorithm SHA256
```

---

## 3 步快速开始

1. **安装**：从 [Releases v2.2.2](https://github.com/a17339529088/agentveil/releases/tag/v2.2.2) 下载一键安装包并完成安装。
2. **创建并启动环境**：打开管理器，新建 Profile（可按需配置代理、系统环境、分辨率与缩放），点击**启动**。
3. **接入自动化或 AI**：
   - 接入 **Playwright / Puppeteer**：阅读 [独立内核对接指南](docs/kernel-cli.md)
   - 接入 **AI Agent（MCP / REST API）**：阅读 [API & MCP 对接指南](docs/api-and-mcp.md)

---

## 文档导航

- [安装与快速上手（Quick Start）](docs/quick-start.md)
- [独立内核 CLI 与 Playwright / Puppeteer 对接](docs/kernel-cli.md)
- [管理器 REST API 与 AI MCP 接入指南](docs/api-and-mcp.md)
- [常见问题与更新日志（FAQ & Changelog）](docs/faq.md)

---

## 交流群与试用授权

本仓库仅用于公开发布安装包与对外对接文档（只读）。

如需**技术交流、获取试用授权、企业批量部署或定制支持**，欢迎加入官方交流群：

- **QQ 交流群【指纹】**：[点击直接加入群聊](https://qm.qq.com/q/fYVnZzDIuO)（`https://qm.qq.com/q/fYVnZzDIuO`）
