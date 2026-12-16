# AgentVeil 指纹满绿实战指南（All-Green Fingerprint Guide）

本指南基于 **Chromium 153 (`v2.4.2+` / `v2.4.3`)** 在真实物理机、无独显云电脑与无桌面 Linux 服务器（Ubuntu / Debian / Docker / Colab + `Xvfb`）上的 `demo.fingerprint.com/playground` 实测结果整理，帮助你用最稳妥的配置达成全项绿灯。

---

## 一、核心原则：同系统优先（满绿第一铁律）

FingerprintJS Pro 等新一代风控引擎会做**跨层一致性交叉校验**（OS/UA ↔ WebGL 后端与扩展 ↔ 字体渲染引擎 FreeType/DirectWrite ↔ Canvas 栅格化 ↔ TCP/IP TTL）：

| 宿主机环境 | 推荐 Profile 系统 (`os`) | 实测 `demo.fingerprint.com/playground` 表现 | 说明 |
| :--- | :--- | :--- | :--- |
| **Windows 物理机 / 云电脑** | **`windows`**（默认） | **全绿**（`tampering: false`、`anomaly_score: 0`、`rare_device: false`、`VM: false`） | 原生 DirectWrite + D3D11，无独显云电脑自动启用主流 42 卡画像池 |
| **Linux 服务器 / Docker / Colab（无独显）** | **`linux`**（推荐） | **全绿**（实测 **`suspect_score: 7`、`tampering: false`、`tampering_ml_score: 0`、`anomaly_score: 0`、`anti_detect_browser: false`、`VM: false`、`rare_device: false (<p95)`**） | 宿主机 FreeType 渲染与 Linux Mesa OpenGL 4.6 显卡完全自洽 |
| **Linux 服务器强行伪装 Windows 11** | `windows`（需配合 Win11 字体包） | `VM: false`、`Bot: false`、`DevTools/Incognito/Privacy: false`，`suspect_score` 可压到 `~31`，但 **FPJS Pro 仍可能报 `Browser Tampering` / `Rare Device`** | 受限于 Linux FreeType 与 Windows DirectWrite 底层文字/Canvas 栅格化差异及 TCP TTL（64 vs 128） |

> **一句话结论**：
> - 要 **100% 满绿过最严风控**，请坚持 **Linux 机器跑 `linux` 画像、Windows 机器跑 `windows` 画像**；
> - 若业务必须在 Linux 服务器上使用 `windows` UA/字体，请按下方第三节安装官方 **Windows 11 核心字体包**，可将 `Virtual Machine`、`Bot`、`Emoji` 与字体指标全部拉齐。

---

## 二、Linux 服务器 / Docker / Colab 开箱满绿清单（实测 `suspect_score: 7`）

### 1. 基础运行条件
- 使用最新管理器（包含 **Linux Mesa/Intel/AMD/NVIDIA `OpenGL 4.6` 显卡池**，确保 Linux 画像不再被误配 Windows `Direct3D11`）与最新 Chromium 153 内核（已修复无窗口管理器下 `outerWidth/outerHeight == 0` 导致的 `anomaly_score: 1`）。
- 必须启动 `Xvfb :99` 虚拟屏幕并在启动管理器时传入 `DISPLAY=:99`（详见 [Linux 部署指南](linux-deploy.md)）。

### 2. 推荐 Profile 参数（MCP / WebUI）
```json
{
  "name": "linux-all-green",
  "os": "linux",
  "timezone": "America/Chicago",
  "locale": "en-US",
  "webrtc_mode": "proxy",
  "headless": false
}
```
> **关键核对项**：
> 1. **时区与代理出口 IP 一致**：例如美国中部 IP 配 `America/Chicago`，避免触发 `vpn_methods.timezone_mismatch: true`；
> 2. **使用住宅代理（Residential Proxy）**：数据中心 IP（如 GCP/AWS）即使指纹全绿也会被标记 `datacenter_result: true` / `vpn: true`；换住宅代理后 `VPN` 项也会变绿；
> 3. **保持 `headless: false` + `Xvfb :99`**：由真实有头模式配合虚拟屏幕渲染，杜绝 Headless 特征；
> 4. **不要给 Linux Profile 填 Windows `Direct3D11` 显卡**：新版管理器在无独显 Linux 宿主机上已自动分配主流 Linux `OpenGL 4.6` 显卡（如 `ANGLE (Intel, Mesa Intel(R) UHD Graphics 620 (KBL GT2), OpenGL 4.6)`）。

### 3. 实测验收基准（无独显 Colab Linux + Xvfb）
- `suspect_score`: **`7`**
- `tampering`: **`false`**（`tampering_ml_score: 0`、`anomaly_score: 0`、`anti_detect_browser: false`）
- `virtual_machine`: **`false`**（`0.24`）
- `rare_device`: **`false`**（`<p95`）
- `bot`: **`"not_detected"`**
- `developer_tools` / `incognito` / `privacy_settings` / `ip_blocklist`: **全 `false`**

---

## 三、Linux 运行 Windows 11 画像：官方核心字体包部署

如果你的 Linux 服务器确实需要运行 `os: "windows"` 画像，必须导入真实的 Windows 11 核心字体包（**严禁混入 macOS 字体如 `Arial Unicode MS`**，否则会直接暴露跨平台字体污染）。

### 1. 官方 Windows 11 核心字体包下载与校验
已托管于 GitHub Releases（从真实物理机 Windows 11 提取，共 **119 个核心字体**，含 `seguiemj.ttf`、`segoeui*.ttf`、`calibri*.ttf`、`msgothic.ttc`、`simhei.ttf`、`MSUIGHUR.TTF`、`mingliub.ttc` 等）：

- **下载地址**：[`av_win11_core_fonts.zip`](https://github.com/a17339529088/agentveil/releases/download/v2.4.2/av_win11_core_fonts.zip)（`68.6 MB`）
- **SHA256**：`3676c846c00e59c443e77461570a63c095fb559cb2c496367df5dc7ab538e6b6`

### 2. 一键导入到 Linux 管理器

**方式 A：WebUI 上传（推荐）**
1. 下载 `av_win11_core_fonts.zip`；
2. 打开管理器 WebUI → **内核与字体隔离（Windows 字体包）** → 上传该压缩包即可，管理器会自动解压到 `<data-dir>/fonts/win/` 并生成独立 `fontconfig` 隔离配置（自动开启 `hintslight` 亚像素抗锯齿与 `Segoe UI Emoji` 回退，使 `emoji.width` 精确对齐真实 Win11 的 `1757.5`）。

**方式 B：Linux 终端一行命令导入**
```bash
mkdir -p /opt/agentveil/data/fonts/win
curl -fL "https://github.com/a17339529088/agentveil/releases/download/v2.4.2/av_win11_core_fonts.zip" -o /tmp/av_win11_core_fonts.zip
unzip -o -j /tmp/av_win11_core_fonts.zip -d /opt/agentveil/data/fonts/win && rm -f /tmp/av_win11_core_fonts.zip
ls /opt/agentveil/data/fonts/win | wc -l   # 应输出 119
```

### 3. Linux 跑 Windows 画像的实测效果与已知边界
- **已对齐项**：`fonts` 检出 7 个纯正 Win11 字体（`Calibri / Leelawadee / MS UI Gothic / Marlett / Microsoft Uighur / Segoe UI Light / SimHei`）、`emoji.width = 1757.5`、`font_preferences` 亚像素浮点值、`audio = 124.04347776696522`、`math`、`virtual_machine: false (0.19)`、`Bot / DevTools / Incognito` 全绿。
- **已知跨 OS 边界**：Linux 底层使用 FreeType 而非 Windows DirectWrite 渲染 Canvas 文字，且 Linux 网络栈 TCP TTL 默认为 64（Windows 为 128），在 FPJS Pro 等极严站点上仍可能触发 `Browser Tampering` / `Rare Device`。如需过 FPJS Pro 全绿，请切换至 **Windows 宿主机** 或在 Linux 上使用 **原生 `linux` 画像**。

---

## 四、Windows 物理机 / 无独显云电脑满绿清单

1. **物理机（带 Intel / NVIDIA / AMD 显卡）**：
   - 使用 WebUI **「一键推荐配置」**（自动启用 `device_gpu_spoof_mode: "host"` + `webrtc_mode: "proxy"` + `enable_fp_noise: "canvas,audio"`）；
   - 配置与目标地区一致的**住宅代理**（管理器自动开启 `geoip` 对齐时区与语言）。
2. **无独显云电脑 / VM（天翼云 / 阿里云无影 / 华为云桌面 / VMware）**：
   - 使用 **「一键推荐配置」**，管理器自动识别虚拟显卡并切换至 `device_gpu_spoof_mode: "free"` + 42 款主流 Windows 11 桌面显卡画像池（排除 RTX 4090/5090 等稀有卡避免 `Rare Device`），配合住宅代理即可全绿。
