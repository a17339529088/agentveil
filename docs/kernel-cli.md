# 独立内核对接指南（CLI & CDP）

如果你已经拥有自己的任务调度器或自动化框架，可以直接下载独立内核包 `CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.3.3-win64.zip`（或 Linux 内核包），通过命令行启动并用 CDP / Playwright / Puppeteer 接管。

## 常用启动参数

以下为对外开放的常用业务启动参数：

| 参数 | 说明 | 示例 |
| :--- | :--- | :--- |
| `--user-data-dir=<path>` | 指定独立用户数据目录（多开隔离必填） | `--user-data-dir=D:\profiles\p01` |
| `--remote-debugging-port=<port>` | 开启本机 CDP 调试端口 | `--remote-debugging-port=9222` |
| `--remote-allow-origins=*` | 允许本地自动化客户端连接 CDP WebSocket | `--remote-allow-origins=*` |
| `--proxy-server=<url>` | 为当前实例指定出口代理 | `--proxy-server=socks5://127.0.0.1:1080` |
| `--lang=<locale>` | 指定界面与 Accept-Language 语言 | `--lang=en-US` |
| `--timezone=<IANA>` | 指定浏览器时区 | `--timezone=America/New_York` |
| `--window-size=W,H` | 启动窗口宽高 | `--window-size=1280,800` |
| `--window-position=X,Y` | 启动窗口左上角坐标（适合多开平铺） | `--window-position=20,40` |
| `--no-first-run` | 跳过首次运行引导 | `--no-first-run` |
| `--no-default-browser-check` | 跳过默认浏览器检查 | `--no-default-browser-check` |
| `--device-seed=<int>` | 指定环境唯一 Seed（用于确定性指纹隔离） | `--device-seed=10086` |
| `--device-platform=<os>` | 指定目标系统标识（`windows` / `linux` / `macos`） | `--device-platform=windows` |
| `--device-hardware-concurrency=<n>` | 指定逻辑核心数（建议 `8` 或 `16`） | `--device-hardware-concurrency=8` |
| `--device-memory=<gb>` | 指定设备内存 GB（建议 `8`） | `--device-memory=8` |
| `--device-gpu-spoof-mode=<mode>` | GPU 伪装模式（物理机建议 `host`，云电脑/VM 建议 `free`） | `--device-gpu-spoof-mode=host` |
| `--enable-fp-noise=<list>` | 启用底层确定性噪声隔离（推荐 `canvas,audio`） | `--enable-fp-noise=canvas,audio` |

> **说明**：
> - 日常风控检测与自动化验证请优先使用**有头模式（默认带界面）**，不要加 `--headless`。
> - 上述为独立启动内核对外开放的基础静态环境参数；进程内热切、拟人化交互、无独显云电脑 WebGPU 兜底及 WebRTC 代理出口 IP 匹配等高阶能力需通过**官方智帷管理器**统一调度使用（或联系获取企业独立内核商业授权）。

---

## 命令行启动示例（Windows）

```powershell
.\chrome.exe `
  --user-data-dir="D:\agentveil-profiles\demo-1" `
  --remote-debugging-port=9222 `
  --remote-allow-origins=* `
  --no-first-run `
  --no-default-browser-check `
  --window-size=1280,800
```

启动后访问 `http://127.0.0.1:9222/json/version`，确认返回 `webSocketDebuggerUrl` 即表示就绪。

---

## Playwright 接入示例（Python）

推荐通过 `connect_over_cdp` 连接到已启动的内核实例，避免自动化框架注入多余启动参数：

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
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

## 通过管理器统一调度（推荐）

如果需要批量管理上百个独立环境、持久化代理、AI MCP 直连或局域网多机远程控制，推荐使用管理器统一拉起内核，详见 [API & MCP 对接指南](api-and-mcp.md)。
