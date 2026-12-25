# 常见问题与更新日志

## 常见问题（FAQ）

### 1. Windows 安装时提示“未知发布者”或杀毒软件拦截怎么办？
安装包尚未接入商业 EV 代码签名证书，Windows SmartScreen 可能会弹出常规提醒：
- 请先对照 [首页 SHA256 校验值](../README.md#下载与校验最新版-v252) 核验文件完整性；
- 确认哈希一致后，点击「更多信息」→「仍要运行」即可正常安装。

### 2. 如何同时启动多个互不遮盖的可视化窗口？
`v2.5.2` 起管理器已内置**分辨率与缩放感知的屏幕网格自动推荐**：
- 创建/编辑 Profile 时，直接选择缩放比例（如 `0.75`）和屏幕网格槽位（如 `2×2` / `3×2`），管理器会根据当前显示器分辨率和缩放自动计算位置并支持在共享底座下原生效缩放；
- 如果不需要桌面真窗口，推荐直接开启**无头模式**，在管理器顶部点击 **「⊞ 全景墙」** 集中监控与随时接管。

### 3. 代理连不上或超时怎么排查？
- 优先在管理器中使用 **代理测试** 功能验证出口连通性；
- `v2.5.2` 已支持自动识别主流代理商常见格式（如 `host:port:user:pass`、`http://host:port:user:pass`、`socks5://host:port:user:pass` 及标准 `http://user:pass@host:port`）；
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

### v2.5.2
- **Windows 11 风格无头全景任务视图墙（Mission Control Wall）**：顶部新增独立 **「⊞ 全景墙」** 快捷按钮，支持沉浸式星空壁纸全屏视图、`⚡ 实时模式`（~4 FPS 动态刷新 / 省电模式切换）以及底部 Dock 按「全部无头 / AI 接管中 / 人工接管中」快速筛选。
- **页内零弹窗实时观察与人工接管**：点击全景墙任意窗口直接在管理器页内展开实时画面（默认观察模式不打断 AI，随时点击「主动接管 / 交还给 AI」）；支持流畅/标准/高清清晰度热切换、自动同步多标签页（新建/切换/关闭）、原生中英文输入法与 `Ctrl+V` 粘贴；Web 端同时支持硬件加速 WebRTC H.264 推流（无显卡自动软件回退）。
- **Linux 无头免 VNC 体验升级**：无头模式环境几何尺寸与窗口表现全面贴合真实桌面，Linux 服务器无需常驻 VNC / Xvfb 即可直接通过全景墙完成日常监控与人工接管；共享底座多环境标签页严格隔离。
- **多开缩放与屏幕网格自动推荐**：支持共享底座下原生缩放，并根据当前显示器分辨率与缩放比例自动推荐不遮挡的窗口启动网格槽位；AI 控制默认不设超时，支持随时主动交还。
- **代理多格式自动规范化**：自动兼容 `host:port:user:pass`、`http://host:port:user:pass`、`socks5://host:port:user:pass` 等常见代理商格式。

### v2.5.1
- **多环境体验与兼容性升级**：优化多环境配置一致性、字体显示效果与硬件配置自动分配；管理器新增智能输入模式与外部配置幂等导入，优化多开关闭进程回收。

### v2.5.0
- **60fps AI 视觉伴随与防人工抢占物理锁**：内核原生渲染矢量 AI 指针、点击涟漪与柔光边框，AI 操作期间支持按 `Esc` 瞬时解锁人工接管。
- **常驻 CDP 长连接池与分组单窗口闭环**：大幅压缩 AI 快照与批量操作往返延迟；共享底座按分组精准清理占位空窗并自动回收手动关闭的窗口。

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
