# 常见问题与更新日志

## 常见问题（FAQ）

### 1. Windows 安装时提示“未知发布者”或杀毒软件拦截怎么办？
安装包尚未接入商业 EV 代码签名证书，Windows SmartScreen 可能会弹出常规提醒：
- 请先对照 [首页 SHA256 校验值](../README.md#下载与校验最新版-v241) 核验文件完整性；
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

### 5. WebRTC、DNS 防泄露与 Canvas / WebGL / Audio 哈希隔离如何配置？
- **WebRTC**：保持默认 `webrtc_mode: "proxy"` 并为 Profile 配置代理即可自动防泄露；Windows `v2.3.0` 起支持自动匹配代理出口公网 IP，并保留 TURN 中继以兼容真实音视频通话。如需完全关闭候选地址可改为 `"disable"`。
- **DNS 防泄露**：配置 `http://` / `https://` / `socks5://` / `socks5h://` 代理后管理器会自动防止本地 DNS 泄露；若未配置 Profile 代理，浏览器直连宿主机网络则遵循系统 DNS。
- **Canvas / WebGL / Audio 哈希隔离**：新版新建环境（桌面端、WebUI 与 MCP `recommended: true`）默认开启 `enable_fp_noise: "canvas,audio"`，不同 `fingerprint_seed` 的环境哈希独立且稳定；老版本创建的存量环境可在编辑 Profile 时手动设为 `canvas,audio`。
- **无独显云电脑提示虚拟机**：实体机建议 `device_gpu_spoof_mode` 保持默认 `host`；无独立显卡的云电脑建议改为 `free` 并搭配住宅代理与常见桌面分辨率（如 `1920x1080`）。

---

## 更新日志（Changelog）

### v2.4.1
- **云电脑 / 无显卡“去稀有设备”专项升级**：全面对齐 `free` 模式下的 WebGL1 / WebGL2 硬件参数、扩展清单与着色器精度至主流 Windows 桌面真机标准，消除软件渲染特征泄露。
- **42 款高占比主流真机随机组合库**：覆盖 Intel 核显、NVIDIA GTX/RTX 与 AMD 常见桌面型号 × 5 档主流分辨率，按环境 Seed 确定性分散组合，既融入真实主流人群又避免环境撞机。
- **Linux Windows 核心字体隔离**：Linux 服务器运行 Windows 环境时支持自动加载隔离的 Windows 核心字体，提升跨平台字体一致性。

### v2.4.0
- **隐身与环境一致性全面升级**：后台标签页保持自然活跃焦点状态，媒体查询指针/悬停特性与环境系统严格一致，存储配额校准至合理桌面区间，并消除控制台调试探针带来的异常检测风险。
- **自然交互引擎升级**：全面升级管理器内置的鼠标轨迹、悬停微调、自然打字节奏与平台滚轮行为，同时保持单环境写操作严格串行、多环境全并发。
- **多开资源保护与授权提醒**：新增 `GET/PUT /api/settings/resources` 并发上限与空闲回收保护（超限返回 `429 RESOURCE_LIMIT_EXCEEDED`），`GET /api/activation` 新增 `days_remaining` 与 `expiring_soon` 到期提醒字段。
- **全端对齐与人机协同**：Linux 无桌面管理器持续对齐桌面端全功能 WebUI（环境编辑/推荐配置/代理池/实时画面接管/一次性 CDP 票据与局域网暴露）。

### v2.3.0
- **跨平台与 Docker 交付**：同步提供 Windows x64、Linux x64 独立内核、Linux 无桌面管理器与 Docker 多架构（`amd64` / `arm64`）离线镜像。
- **WebRTC 与 DNS 防泄露升级**：修正 WebRTC 强制策略参数，新增 SOCKS 代理自动防 DNS 泄露；Windows 内核新增代理出口 IP 自动匹配能力（同时保留 TURN 中继音视频通话且不泄露真实 IP）。
- **指纹加噪与 MCP 体验完善**：桌面端、WebUI 与 MCP `profile_create` 默认启用 `canvas,audio` 哈希隔离，并在 MCP 工具描述与技能文档中完整补充防泄露与环境配置说明。
- **自然交互与可视化光标**：优化鼠标与键盘自动化交互，新增跨 iframe 可视化光标提示。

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
