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

- **环境生命周期（7）**：`profile_list`、`profile_create`（内置暴露 `humanize`、`human_preset`、`show_automation_cursor`、`automation_cursor_color`、`stealth_js`、`webrtc_mode`、`color_scheme`、`incognito_mode`、`clipboard_sync`、`geoip`、`block_images`、`virtual_camera_enabled`、`net_sniff_enabled` 等全部常用开关）、`profile_update`、`profile_delete`、`profile_start`、`profile_stop`、`profile_freeze`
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
  "same_vendor_gpu": true
}
```

> **防关联与低风控要点**：① `stealth_js: false`（内核已在 C++ 原生隐藏自动化，无需额外 JS 注入）；② `geoip: true` 自动匹配代理 IP 城市时区，消除 `timezone_mismatch`；③ 建议「一环境一独立住宅代理 + 长期复用固定 Profile」，避免同一出口 IP 短时间反复新建空白环境。

---

## 二、常用 HTTP REST API 速查

默认监听本机 `http://127.0.0.1:45817`。

| 接口 | 方法 | 说明 |
| :--- | :---: | :--- |
| `/api/status` | `GET` | 查询管理器运行状态、环境总数与运行数 |
| `/api/profiles` | `GET` | 获取全部环境列表 |
| `/api/profiles` | `POST` | 新建环境（支持名称、系统、代理、分辨率、缩放、启动参数等） |
| `/api/profiles/{id}` | `PUT` / `DELETE` | 更新或删除指定环境 |
| `/api/runtime/start` | `POST` | 启动环境：`{"profile_id": "...", "headless": false}`，返回 `cdp_port` |
| `/api/runtime/stop?profile_id={id}` | `POST` | 停止指定环境 |
| `/api/runtime/stop-all` | `POST` | 停止全部运行中的环境 |
| `/api/runtime/freeze?profile_id={id}` | `POST` | 冻结页面（`/unfreeze` 恢复） |
| `/api/proxies` | `GET` / `POST` | 查询或新增代理 |
| `/api/proxy/test` | `POST` | 测试代理连通性：`{"proxy": "http://user:pass@host:port"}` |

### 局域网 CDP 代理（可选）

当在管理器中开启 **CDP 局域网暴露** 后，外部自动化程序可通过统一代理地址接入指定环境的 CDP（自动重写 `webSocketDebuggerUrl`）：

```text
http://<LAN_IP>:45817/cdp/<profile_id>/json/version
```

> 请携带请求头 `Authorization: Bearer <YOUR_LAN_TOKEN>`，且仅建议在受信任的局域网环境内开启，切勿直接暴露到公网。
