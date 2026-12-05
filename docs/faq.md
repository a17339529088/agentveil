# 常见问题与更新日志

## 常见问题（FAQ）

### 1. Windows 安装时提示“未知发布者”或杀毒软件拦截怎么办？
安装包尚未接入商业 EV 代码签名证书，Windows SmartScreen 可能会弹出常规提醒：
- 请先对照 [首页 SHA256 校验值](../README.md#下载与校验v221--windows-x64) 核验文件完整性；
- 确认哈希一致后，点击「更多信息」→「仍要运行」即可正常安装。

### 2. 如何同时启动多个互不遮盖的可视化窗口？
创建 Profile 时，配置以下参数即可实现自动缩放与横向平铺：
- `page_scale_mode`: `"fixed"`
- `page_scale_factor`: `0.75`
- `launch_args`: `["--window-size=600,760", "--window-position=20,40"]`（按窗口序号递增横坐标 `X`）

### 3. 代理连不上或超时怎么排查？
- 优先在管理器中使用 **代理测试** 功能验证出口连通性；
- 若使用带账号密码的代理，请确认格式为 `http://user:pass@host:port` 或 `socks5://user:pass@host:port`；
- 如本地同时开启了系统代理/VPN，注意排查路由冲突。

### 4. Playwright 连接后脚本退出把浏览器关了怎么办？
使用 `connect_over_cdp` 连接外部已启动浏览器时，脚本结束**不要调用 `browser.close()`**（Puppeteer 请用 `browser.disconnect()`），即可保持浏览器窗口与登录态继续运行。

---

## 更新日志（Changelog）

### v2.2.1
- **新建/复制环境代理池体验修复**：打开「新建/编辑 Profile」时默认展开「基础与运行」与「网络与代理（含代理池）」分组；修复「复制环境」未自动拉取代理池列表的问题；改为代理列表与代理池并行加载并在空池时给出明确引导文案。

### v2.2.0
- **干净官方基线 Chromium 153.0.8010.27 内核**：基于干净官方 153 基线重构指纹与渲染隔离补丁（UA-CH 153 版本一致、WebGL/WebGPU、Audio/Font/ClientRects/MeasureText/Canvas Readback 全面校准），显著降低风控异常分；
- **MCP 全链路闭环与 17 工具收口**：支持直接传 `profile_id` 操控 `browser_spaces` / `browser_tabs` / `browser_navigate` / `browser_snapshot` / `browser_act` / `browser_batch` / `browser_eval`；
- **标准 CDP Snapshot 自动降级**：`browser_snapshot` 支持 `only_within_viewport` / `full_page` / `subtree` 及 `interactive` / `viewport` / `full` 别名，自动兼容标准 Chromium AXTree；`browser_eval(mode="screenshot")` 返回规范 Base64 PNG；
- **平滑覆盖升级**：全新品牌图标，一键安装包自动覆盖旧版 `v2.1.0` 并保留全部 Profile、代理与授权配置。

### v2.1.0
- **内核升级**：内置 Chromium `153.0.8010.27` 正式版内核，内置 19 个 Google 网络语音；
- **AI MCP 升级**：支持本机 stdio 与局域网 Streamable HTTP（`/mcp`）双模式；
- **局域网多网卡暴露**：支持在线勾选多张网卡实时启停 `/mcp` 与 `/cdp/<profile_id>` 代理，支持 Bearer Token 鉴权与一键复制客户端配置；
- **交付体系**：同步提供一键安装包、管理器绿色包与独立内核包及完整 SHA256 校验清单。
