# 独立内核对接指南（CLI & CDP）

如果你拥有自己的调度程序或自动化框架，可以下载独立内核包 `CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.3.4-win64.zip`（或对应 Linux 内核包），通过命令行启动并配合官方管理器或独立内核商业授权接入 CDP / Playwright / Puppeteer。

> **重要说明（检测通过与 CDP 接入必读）**：
> - **推荐使用官方管理器统一调度**：如需开箱通过主流风控检测与完整自动化隔离，推荐优先使用官方智帷管理器拉起环境，并通过管理器提供的标准 CDP 代理（`/api/profiles/<id>/cdp` 或一次性票据 `/api/profiles/<id>/cdp-ticket`）接入 Playwright / Puppeteer。
> - **独立命令行接入 CDP**：脱离官方管理器直接连接内核原生 CDP 端口，需要配置有效的**独立内核商业授权**；未授权状态下直接连接原生 CDP 会返回 `403`。
> - **不要使用 `--headless` 或 `playwright.launch()`**：自动化请优先使用有头模式（Linux 无桌面环境使用 `Xvfb`），并始终通过 `connect_over_cdp` 连接已启动的实例，避免自动化框架注入额外的特征参数。

---

## 使用方式与能力边界说明

直接命令行拉起独立内核仅开放基础静态环境参数；完整过检测与自动化能力需通过**官方智帷管理器**或**独立内核商业授权**使用：

| 能力项 | 无授权直接命令行启动 | 官方智帷管理器 / 独立内核商业授权 |
| :--- | :---: | :---: |
| 基础静态环境参数（Seed / 平台 / CPU / 内存 / GPU 模式 / 基础噪声 / 代理 / 语言 / 时区） | 支持 | 支持 |
| CDP 接入（Playwright / Puppeteer / DevTools） | 不支持（原生端口拒绝） | 支持（官方管理器提供代理与一次性票据；商业授权支持本机直连） |
| 自动化特征隐藏 | 不支持 | 支持 |
| 拟人化鼠标与键盘交互 | 不支持 | 支持 |
| 无独显云电脑 / VM 图形渲染与 WebGPU 适配 | 不支持 | 支持 |
| WebRTC 代理出口公网 IP 自动防泄露匹配 | 不支持 | 支持 |

> 如果你直接命令行启动后在风控检测网站未通过，通常是因为上述高阶防检测能力未在无授权直启模式下生效，请改用**官方智帷管理器**启动，或联系官方交流群获取**独立内核商业授权**。

---

## 允许外部管理器 / CLI 使用的启动参数

以下为对外开放、可在独立启动或自研管理器中传入的参数：

| 参数 | 说明 | 推荐示例 |
| :--- | :--- | :--- |
| `--user-data-dir=<path>` | 指定独立用户数据目录（**多开隔离与开启 CDP 必填**） | `--user-data-dir=D:\profiles\p01` |
| `--remote-debugging-port=<port>` | 开启本机 CDP 调试端口 | `--remote-debugging-port=9222` |
| `--remote-allow-origins=*` | 允许本地自动化客户端连接 CDP WebSocket | `--remote-allow-origins=*` |
| `--proxy-server=<url>` | 为当前实例指定出口代理（支持 HTTP / SOCKS5） | `--proxy-server=socks5://127.0.0.1:1080` |
| `--lang=<locale>` | 指定界面与 `Accept-Language` 语言（建议与代理地区一致） | `--lang=en-US` |
| `--timezone=<IANA>` | 指定浏览器时区（建议与代理出口 IP 地区一致） | `--timezone=America/New_York` |
| `--window-size=W,H` | 启动窗口宽高 | `--window-size=1280,800` |
| `--window-position=X,Y` | 启动窗口左上角坐标（适合多开平铺） | `--window-position=20,40` |
| `--no-first-run` | 跳过首次运行引导 | `--no-first-run` |
| `--no-default-browser-check` | 跳过默认浏览器检查 | `--no-default-browser-check` |
| `--device-seed=<int>` | 指定环境唯一 Seed（用于确定性指纹隔离，每个环境不同） | `--device-seed=10086` |
| `--device-platform=<os>` | 指定目标系统标识（`windows` / `linux` / `macos`） | `--device-platform=windows` |
| `--device-hardware-concurrency=<n>` | 指定逻辑核心数（建议 `8` 或 `16`） | `--device-hardware-concurrency=8` |
| `--device-memory=<gb>` | 指定设备内存 GB（建议 `8`） | `--device-memory=8` |
| `--device-gpu-spoof-mode=<mode>` | GPU 伪装模式（物理机推荐 `host`，无独显云电脑/VM 推荐 `free`） | `--device-gpu-spoof-mode=host` |
| `--enable-fp-noise=<list>` | 启用底层确定性噪声隔离（推荐 `canvas,audio`） | `--enable-fp-noise=canvas,audio` |

---

## 推荐命令行启动示例（Windows）

> 物理机请保持 `--device-gpu-spoof-mode=host`；无独显云电脑/虚拟机请改为 `--device-gpu-spoof-mode=free`。

```powershell
.\chrome.exe `
  --user-data-dir="D:\agentveil-profiles\demo-1" `
  --remote-debugging-port=9222 `
  --remote-allow-origins=* `
  --no-first-run `
  --no-default-browser-check `
  --window-size=1280,800 `
  --lang=en-US `
  --timezone=America/New_York `
  --device-seed=10086 `
  --device-platform=windows `
  --device-hardware-concurrency=8 `
  --device-memory=8 `
  --device-gpu-spoof-mode=host `
  --enable-fp-noise=canvas,audio
```

---

## 推荐命令行启动示例（Linux）

> **Linux 必看要点**：
> 1. **必须传非默认 `--user-data-dir=<独立路径>`**：Chromium 153 安全策略要求必须显式指定独立数据目录，否则会直接忽略 `--remote-debugging-port`，导致 CDP 端口不监听。
> 2. **默认仅监听 `127.0.0.1`**：如需跨机器远程连 CDP，请通过官方管理器开启局域网暴露，或使用 `ssh -L 9222:127.0.0.1:9222` 端口转发。
> 3. **无桌面服务器请先启动 `Xvfb`**，`root` 用户请保留 `--no-sandbox`，无显卡服务器请使用 `--device-gpu-spoof-mode=free`。

```bash
# 首次运行确认依赖齐全（无输出即正常）
ldd ./browser/chrome | grep "not found" || echo "ALL_LIBS_OK"

# 无桌面服务器先起虚拟屏幕 :99
Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp &

# 启动独立内核（root 用户请保留 --no-sandbox）
DISPLAY=:99 ./browser/chrome \
  --user-data-dir="/tmp/agentveil-profile-1" \
  --remote-debugging-port=9222 \
  --remote-allow-origins=* \
  --no-sandbox \
  --no-first-run \
  --no-default-browser-check \
  --window-size=1280,800 \
  --lang=en-US \
  --timezone=America/New_York \
  --device-seed=10086 \
  --device-platform=linux \
  --device-hardware-concurrency=8 \
  --device-memory=8 \
  --device-gpu-spoof-mode=free \
  --enable-fp-noise=canvas,audio &

# 验证 CDP 已正常开启（返回包含 webSocketDebuggerUrl 的 JSON 即就绪）
curl -s http://127.0.0.1:9222/json/version
```

---

## Playwright 接入示例（Python）

请通过 `connect_over_cdp` 连接，不要使用 `p.chromium.launch()` 直接拉起（避免框架注入自动化暴露参数）：

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    # 独立内核商业授权：直连 http://127.0.0.1:9222
    # 官方管理器托管：连接管理器分配的 CDP 代理或一次性票据 ws_url
    browser = p.chromium.connect_over_cdp("http://127.0.0.1:9222")
    context = browser.contexts[0]
    page = context.pages[0] if context.pages else context.new_page()
    page.goto("https://example.com", wait_until="domcontentloaded")
    print("Title:", page.title())
    # 仅断开连接，不要调用 browser.close()（除非你希望关闭浏览器进程）
```

---

## Puppeteer 接入示例（Node.js）

```javascript
import puppeteer from "puppeteer-core";

const browser = await puppeteer.connect({
  browserURL: "http://127.0.0.1:9222",
  defaultViewport: null,
});

const pages = await browser.pages();
const page = pages[0] || (await browser.newPage());
await page.goto("https://example.com", { waitUntil: "domcontentloaded" });
console.log("Title:", await page.title());
await browser.disconnect();
```

---

## 通过官方管理器统一调度（推荐）

如需批量管理多环境、持久化代理、AI MCP 直连、实时画面人工接管或局域网多机协作，推荐使用官方管理器统一调度，详见 [API & MCP 对接指南](api-and-mcp.md)。
