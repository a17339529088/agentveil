# 管理器 REST API & AI MCP 对接指南

AgentVeil 管理器内置本地 HTTP 控制面与标准 **MCP（Model Context Protocol）Server**，支持本机 AI 客户端直连以及局域网多机远程协同。

---

## 一、AI 客户端接入 MCP

### 1. 本机 stdio 模式

适合与管理器运行在同一台 Windows 机器上的 AI 客户端（Cursor / Claude Desktop / Windsurf / Antigravity 等）：

```json
{
  "mcpServers": {
    "agentveil": {
      "command": "C:\\Path\\To\\CloakBrowserManager-Go.exe",
      "args": ["mcp", "--api-base", "http://127.0.0.1:45817"]
    }
  }
}
```

### 2. 局域网远程 Streamable HTTP 模式

适合「A 机器跑 AI Agent，B 机器（Windows）运行多开指纹浏览器」的跨机架构：

1. 在管理器界面进入 **AI 接入 / Agent 设置**；
2. 勾选需要对外暴露的局域网网卡 IP，开启 **HTTP MCP 暴露** 与 **Bearer Token 鉴权**（无需重启管理器，实时生效）；
3. 复制生成的配置到远程 AI 客户端：

```json
{
  "mcpServers": {
    "agentveil": {
      "type": "http",
      "url": "http://<LAN_IP>:45817/mcp",
      "headers": {
        "Authorization": "Bearer <YOUR_LAN_TOKEN>"
      }
    }
  }
}
```

### 3. 核心 MCP 工具分组（共 20 个工具）

- **环境生命周期（7）**：`profile_list`、`profile_create`（内置暴露 `humanize`、`human_preset`、`show_automation_cursor`、`automation_cursor_color`、`stealth_js`、`webrtc_mode`、`enable_fp_noise`、`fp_canvas_noise_amplitude`、`fingerprint_seed`、`device_gpu_spoof_mode`、`color_scheme`、`incognito_mode`、`clipboard_sync`、`geoip`、`block_images`、`virtual_camera_enabled`、`net_sniff_enabled` 等全部常用开关）、`profile_update`、`profile_delete`、`profile_start`、`profile_stop`、`profile_freeze`
- **代理与模板（2）**：`proxy_manage`（列表/新增/删除/测速）、`template_manage`（模板列表/按模板建环境/删除）
- **系统与局域网配置（1）**：`system_manage`（状态、内核检查、指纹池、局域网多网卡暴露配置）
- **Agent Space 与页面操控（10）**：`browser_spaces`、`browser_tabs`、`browser_navigate`、`browser_snapshot`、`browser_act`（支持元素与坐标操作：`click`/`double_click`/`fill`/`hover`/`scroll`/`press`/`check`/`uncheck`/`drag`/`upload`/`mouse_move`/`click_at`，支持左/右/中键 `button`、长按 `hold_ms`、坐标拖拽 `x,y -> to_x,to_y` 与默认 `force=true` 自动转坐标）、`browser_batch`、`browser_eval`（仅用于读取/提取数据或 `mode="screenshot"` 截图）、`browser_network`（开启/读取/停止页面网络抓包）、`browser_console`（枚举页面与扩展 `service_worker` 并读取 console/异常日志）、`browser_downloads`（列出/触发/监听/取消下载任务）

> 推荐低 Token 调用链路：`profile_list` → `profile_start` → `browser_spaces(action="create", reuse=true)` → `browser_navigate` → `browser_snapshot` → `browser_act` / `browser_batch`（支持直接传 `profile_id`，无需手动建池）。

### 4. 页内鼠标拟人轨迹、不干扰用户的 AI 光标与真实鼠标优先原则

- **真实鼠标优先**：凡是能通过 `browser_act` / `browser_batch` 鼠标操作完成的点击、悬停、右键、长按、拖拽与滚动，**请勿使用 `browser_eval` 里的 JS `el.click()` 模拟点击**，以确保触发真实 `isTrusted` 指针事件、内核贝塞尔轨迹与页内光标可视化。
- **不抢系统鼠标与窗口焦点**：`browser_act` / `browser_batch` 全程通过浏览器内核 CDP 页内事件驱动，**绝不调用操作系统鼠标 API，也不强制置顶窗口**，用户在电脑上正常操作其他软件完全不受影响。
- **AI 使用时自动显示页内鼠标指针**：AI 执行点击、长按、悬停、拖拽、滚动或坐标移动时，页面会自动挂载非交互式悬浮光标（`closed Shadow DOM` + `pointer-events: none`，带按下波纹与 `≥450ms` 金色「长按」状态），既方便人工实时观察 AI 正在操作哪里，又不会拦截用户自己的点击。
- **长页面自动居中滚动 + 默认 `ref` 转坐标**：点击视口外的 `ref` 时，管理器自动将其居中滚入屏幕（避开顶部/底部固定导航栏），校验可见性后自动转视口坐标点击（MCP 默认 `force=true` 穿透装饰性兄弟蒙层，不再误报 `409 TARGET_OCCLUDED`），并返回实际点击坐标 `(x, y)`；不传 `ref` 调用 `scroll` 时默认以当前页面正中心滚动并返回 `scroll_y` / `remaining_y`。
- **完整鼠标能力**：`button` 支持 `left` / `right` / `middle`；`hold_ms` 支持 `0..10000` 毫秒长按；`drag` 支持元素拖拽与 `x, y -> to_x, to_y` 坐标滑块拖拽。
- **单环境严格串行排队**：管理器对同一 Profile 的写操作（`browser_act` / `browser_batch` / `browser_navigate`）强制按顺序排队执行，避免 AI 并发调用导致步骤穿插乱点，同时不同 Profile 之间保持完全并发。

### 5. AI 自动化环境推荐参考配置（`profile_create` 开启 `recommended: true` 自动应用）

```json
{
  "name": "ai-worker-01",
  "os": "windows",
  "proxy": "http://user:pass@residential-proxy:port",
  "geoip": true,
  "humanize": true,
  "human_preset": "default",
  "show_automation_cursor": true,
  "stealth_js": false,
  "webrtc_mode": "proxy",
  "enable_fp_noise": "canvas,audio",
  "fp_canvas_noise_amplitude": 2,
  "device_gpu_spoof_mode": "host",
  "same_vendor_gpu": true
}
```

> **防泄露与低风控要点**：
> 1. **WebRTC 防泄露与代理 IP 匹配（`webrtc_mode`）**：
>    - `proxy`（默认推荐）：严格禁止非代理 UDP 流量，防止真实 IP 泄露；在 Windows `v2.3.0` 内核下，配置代理后会自动匹配代理出口公网 IP 并隐藏真实局域网 IP，同时保留 TURN 中继通道，真实音视频通话可正常使用且不暴露真实 IP；
>    - `disable`：仅禁止非代理 UDP 流量，不返回公网候选地址；
>    - `real`：不做限制（仅适合直连或自检场景）。
> 2. **SOCKS 代理自动防 DNS 泄露**：当 Profile 配置 `socks5://`、`socks5h://` 或 `socks4://` 代理时，管理器会自动强制域名解析走代理通道，避免本地 DNS 泄露（未配置代理的直连环境则正常使用系统网络）。
> 3. **Canvas / WebGL / Audio 哈希隔离（`enable_fp_noise`）**：默认推荐 `"canvas,audio"`（`recommended: true` 自动启用），配合每个环境独立的 `fingerprint_seed`，可让不同环境的 Canvas、WebGL 读回与 Audio 哈希稳定隔离。旧版本创建的存量 Profile 可通过 `profile_update` 补充开启。
> 4. **GPU 模式（`device_gpu_spoof_mode`）**：物理独显机器建议保持默认 `"host"`（避免硬件能力不一致触发风控异常）；若在**无独立显卡的云电脑/虚拟机**上运行，建议切为 `"free"` 以避免暴露软件渲染器名称。
> 5. **常规最佳实践**：① `stealth_js: false`；② `geoip: true` 自动匹配代理 IP 时区；③ 建议「一环境一独立住宅代理 + 长期复用固定 Profile」，并保持 Profile 系统类型与宿主机一致。

---

## 二、常用 HTTP REST API 速查

默认监听本机 `http://127.0.0.1:45817`。

| 接口 | 方法 | 说明 |
| :--- | :---: | :--- |
| `/api/status` | `GET` | 查询管理器运行状态、环境总数与运行数 |
| `/api/activation` | `GET` / `POST` | 查询当前授权状态（`status`、`expires_at`、`days_remaining`、`expiring_soon`、`features`、`local_machine_id`）或提交激活码 `{"token": "..."}` |
| `/api/profiles` | `GET` | 获取全部环境列表 |
| `/api/profiles` | `POST` | 新建环境（支持名称、系统、代理、分辨率、缩放、启动参数等） |
| `/api/profiles/{id}` | `PUT` / `PATCH` / `DELETE` | 更新（支持 `PUT` 或 `PATCH` 部分更新）或删除指定环境 |
| `/api/profiles/{id}/takeover` | `GET` / `POST` | 查询或切换人工接管状态：`{"active": true, "note": "captcha"}`；接管期间所有 Agent 写操作返回 `423 HUMAN_TAKEOVER_ACTIVE`，交回（`active: false`）后自动恢复 |
| `/api/profiles/{id}/live/tabs` | `GET` | 获取该环境当前活跃标签页列表（供实时画面与人机协同切标签） |
| `/api/profiles/{id}/live/ws` | `WS` | 实时交互画面 WebSocket（推流当前页帧并转发鼠标/滚轮/键盘/跳转事件；WebUI 已内置可视化操作面板） |
| `/api/profiles/{id}/cdp-ticket` | `POST` | 签发 60 秒一次性 CDP 票据，返回免 Header 的 `ws_url` / `http_url`（解决浏览器 DevTools 与 Playwright WS 无法加 `Authorization` 头的问题） |
| `/api/runtime/start` | `POST` | 启动环境：`{"profile_id": "...", "headless": false}`，返回 `cdp_port` |
| `/api/runtime/stop` | `POST` | 停止指定环境（支持 query `?profile_id={id}` 或 JSON body `{"profile_id": "..."}`） |
| `/api/runtime/stop-all` | `POST` | 停止全部运行中的环境 |
| `/api/runtime/freeze?profile_id={id}` | `POST` | 冻结页面（`/unfreeze` 恢复） |
| `/api/settings/lan-exposure` | `GET` / `PUT` | 查询或配置局域网网卡暴露（可选暴露 MCP / CDP 与 Token 鉴权） |
| `/api/settings/resources` | `GET` / `PUT` | 查询或配置多开资源保护策略（并发运行环境上限 `max_concurrent_profiles`、空闲回收阈值等） |
| `/api/proxies` | `GET` / `POST` | 查询或新增代理 |
| `/api/proxy/test` | `POST` | 测试代理连通性：`{"proxy": "http://user:pass@host:port"}` |

### 常见错误码速查

| HTTP 状态码 | 错误标识 | 含义与处理方式 |
| :---: | :--- | :--- |
| `401` | `Unauthorized` | 缺少有效的管理 Token 或 CDP 票据；WS 客户端请先调 `POST /api/profiles/{id}/cdp-ticket` 或传 `?token=<admin_token>` |
| `409` | `profile is not running` | 目标环境尚未启动，请先调 `/api/runtime/start` |
| `423` | `HUMAN_TAKEOVER_ACTIVE` | 当前环境正处于人工接管状态（如人工输入验证码），Agent 应暂停等待，待人工点击「交回 Agent」后继续 |
| `429` | `RESOURCE_LIMIT_EXCEEDED` | 已达到 `/api/settings/resources` 配置的并发运行环境上限，请先停止闲置环境或调高上限 |
| `502` | `DOCUMENT_NOT_READY` | 目标页面仍在加载或渲染进程未就绪，建议稍后重试或检查环境日志 |

### 免自定义 Header 的 CDP 代理连接（Playwright / DevTools）

方式一：先签发 60 秒一次性票据（推荐）：
```bash
curl -X POST http://<HOST>:45817/api/profiles/<profile_id>/cdp-ticket \
  -H "Authorization: Bearer <admin_token>"
# 直接使用返回的 ws_url（如 ws://<HOST>:45817/api/profiles/<profile_id>/cdp?ticket=...）
```

方式二：使用查询参数 `?token=<admin_token>` 直连：
```text
ws://<HOST>:45817/api/profiles/<profile_id>/cdp?token=<admin_token>
```

### 局域网 CDP 代理（可选）

当在管理器中开启 **CDP 局域网暴露** 后，外部自动化程序可通过统一代理地址接入指定环境的 CDP（自动重写 `webSocketDebuggerUrl`）：

```text
http://<LAN_IP>:45817/cdp/<profile_id>/json/version
```

> 请携带请求头 `Authorization: Bearer <YOUR_LAN_TOKEN>`，且仅建议在受信任的局域网环境内开启，切勿直接暴露到公网。


---

## 专职浏览器子 Agent（AI 自动安装 · 模型自选 · 提速 3~5 倍）

管理器本身**不内置任何 AI 模型、不需要填写第三方 LLM API Key**。为了让外部 AI 客户端（Antigravity / Claude Code / Cursor / OpenClaw）以接近内置浏览器的流畅度操控 AgentVeil，MCP 服务原生提供了可自动安装的**短上下文专职浏览器子 Agent 模板**（模型完全由调用者自己控制）：

### 1. 自动安装方式（任选其一）
- **AI 首次调用自动安装**：MCP `initialize.instructions` 已内置引导，AI 首次执行多步网页任务时会自动调用：
  - 工具方式（兼容 100% MCP 客户端）：`system_manage(action="subagent_template", client="antigravity"|"claude-code"|"cursor"|"universal", model="flash"|"haiku")`
  - MCP Prompt：`install_browser_subagent(client=..., model=...)`
  - MCP Resource：`agentveil://subagent/browser-runner`、`agentveil://subagent/claude-code`、`agentveil://subagent/antigravity`、`agentveil://subagent/cursor`
- **手工一键复制**：在管理器 Web 控制台「公网穿透与 MCP 鉴权」面板点击 **「复制专职浏览器子 Agent」**，或调用 `GET http://<HOST>:18817/api/mcp/subagent-template?client=claude-code&model=haiku`。

### 2. 各客户端使用方式
- **Antigravity**：用 `define_subagent(Name="agentveil-browser", EnableMCPTools=true, SystemPrompt=...)` 注册，再以 `invoke_subagent(TypeName="agentveil-browser", Model="flash", Prompt="...")` 委派任务；
- **Claude Code**：保存为 `.claude/agents/agentveil-browser.md`（frontmatter `model: haiku` 可按需自改），主对话直接把网页任务交给 `agentveil-browser` 执行；
- **Cursor**：保存为 `.cursor/rules/agentveil-browser.mdc`。

### 3. 配套无损 MCP 提速参数
- `browser_navigate`、`browser_act`、`browser_batch` 均支持 **`return_snapshot: true`**，动作完成后在同一回合直接带回最新紧凑层级语义树（保留区域/标题/表单结构，同名按钮精准消歧，LLM 往返回合直接减半）；
- `browser_snapshot` 默认以紧凑模式返回（仅 6~15 KB，保留完整语义树；需原始完整 JSON 时传 `verbose: true`）。
