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

### 3. 核心 MCP 工具分组（共 17 个工具）

- **环境生命周期（7）**：`profile_list`、`profile_create`、`profile_update`、`profile_delete`、`profile_start`、`profile_stop`、`profile_freeze`
- **代理与模板（2）**：`proxy_manage`（列表/新增/删除/测速）、`template_manage`（模板列表/按模板建环境/删除）
- **系统与局域网配置（1）**：`system_manage`（状态、内核检查、指纹池、局域网多网卡暴露配置）
- **Agent Space 与页面操控（7）**：`browser_spaces`、`browser_tabs`、`browser_navigate`、`browser_snapshot`、`browser_act`、`browser_batch`、`browser_eval`（支持 JS 求值与 `mode="screenshot"` Base64 PNG 截图）

> 推荐低 Token 调用链路：`profile_list` → `profile_start` → `browser_spaces(action="create", reuse=true)` → `browser_navigate` → `browser_snapshot` → `browser_act` / `browser_batch`（支持直接传 `profile_id`，无需手动建池）。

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
