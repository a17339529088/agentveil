# Linux 伪装 Windows 11 一键部署与全套依赖教程

本指南提供 **AgentVeil（`v2.5.0+`）在纯 Linux（VPS / Docker / WSL2 / Google Colab）上伪装 Windows 11** 所需的**全套开箱交付包**与**逐行可复制命令**。

---

## 1. 需要哪些东西？（已全部打成开箱套件包）

在 Linux 上伪装 Windows 11，核心由两部分组成：

1. **已编译进二进制的底层伪装能力**（无需任何额外 JSON 指纹池）：
   - `CloakBrowser-Kernel-Chromium-153.0.8010.27-<version>-linux-x64.tar.gz`（Chromium 153 内核）
   - `CloakBrowserManager-Go-<version>-linux-amd64`（管理器）
   - 内置 8 项底层 C++ 对齐：WebGL1/2 D3D11 6/6 扩展对齐、`failIfMajorPerformanceCaveat` 放行、`WEBGL_debug_shaders` 真实 ANGLE HLSL、`MediaCapabilities` `powerEfficient: true`、WebGPU `DiscreteGPU` + `16384` + 去移动纹理 + SwiftShader LUID 修复（`virtual_machine: false`）、CSS 系统色/系统字体（`Segoe UI`）、Win11 键盘布局（精确哈希 `691e3845c85c202a1514b6fd7ef17065`）、Windows SAPI 语音（Microsoft David/Mark/Zira）。
2. **宿主机侧字体隔离与启动脚本套件（永久托管于 [`assets`](https://github.com/a17339529088/agentveil/releases/tag/assets) 静态资源包，不随版本清理变化）**：
   - **`AgentVeil-Linux-Win11-Spoof-Kit.tar.gz`**，内含：
     - `fonts/win/`：**140 个真实物理机 Windows 11 提取的核心字体 + Emoji + UI 字体**（完整覆盖 FPJS / 各类风控站检测的全部 Win11 字体）
     - `win11-fonts.conf.template`：**Fontconfig 强隔离模板**（屏蔽 Linux 系统自带的 DejaVu / Noto / Liberation，并关闭 FreeType hinting 与子像素渲染特征）
     - `setup-linux-win11-spoof.sh`：**一键安装脚本**（自动装 Xvfb/运行库、部署字体与 `win11-fonts.conf`、刷新 `fc-cache`，加 `--install-binaries` 自动拉取最新版内核与管理器）
     - `launch-win11-kernel.sh`：**独立内核一键启动脚本**（已预填全部实测通过的 SwiftShader + WebGPU + D3D11 GPU + WebRTC 防泄露参数）

> 仓库内同步保留了脚本与模板源码：[`deploy/linux-win11-spoof/`](../deploy/linux-win11-spoof/)。

---

## 2. 方式 A：Linux VPS / Docker / WSL2 一键全自动部署（管理器 + MCP）

```bash
# 1) 下载并解压 Linux -> Win11 一键伪装套件（含 140 个 Win11 字体 + 隔离配置 + 脚本）
curl -fL "https://github.com/a17339529088/agentveil/releases/download/assets/AgentVeil-Linux-Win11-Spoof-Kit.tar.gz" -o /tmp/win11-spoof-kit.tar.gz
mkdir -p /tmp/win11-spoof-kit && tar -xzf /tmp/win11-spoof-kit.tar.gz -C /tmp/win11-spoof-kit

# 2) 一键安装（加 --install-binaries 会自动顺便拉取最新版内核与管理器到 /opt/agentveil）
bash /tmp/win11-spoof-kit/setup-linux-win11-spoof.sh --base-dir /opt/agentveil --install-binaries

# 3) 启动虚拟显示 Xvfb :99
pgrep -f '[X]vfb :99' >/dev/null || nohup Xvfb :99 -screen 0 1920x1080x24 -ac -nolisten tcp >/tmp/xvfb.log 2>&1 </dev/null &

# 4) 启动管理器（带上 FONTCONFIG_FILE 实现 Win11 字体隔离）
DISPLAY=:99 FONTCONFIG_FILE=/opt/agentveil/data/win11-fonts.conf \
  nohup /opt/agentveil/CloakBrowserManager \
    --no-ui \
    --data-dir /opt/agentveil/data \
    --listen 0.0.0.0:18817 >/tmp/agentveil.log 2>&1 </dev/null &

sleep 2 && tail -n 5 /tmp/agentveil.log
```

启动后，通过 WebUI、REST API 或 MCP 创建环境时指定 **`os: "windows"`** 即可（管理器会自动给无卡 Linux 补齐 `--ignore-gpu-blocklist`、`--use-webgpu-adapter=swiftshader`、`--enable-unsafe-webgpu` 与 `free` 级 D3D11 GPU 参数）：

```bash
TOKEN=$(cat /opt/agentveil/data/admin_token)
curl -sS -X POST http://127.0.0.1:18817/mcp \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"profile_create","arguments":{"name":"win11-profile-1","os":"windows"}}}'
```

---

## 3. 方式 B：Google Colab 一格直接跑通

在 Colab 单元格里直接粘贴运行（自动装到 `/content/agentveil`）：

```bash
%%bash
set -euo pipefail
curl -fL "https://github.com/a17339529088/agentveil/releases/download/assets/AgentVeil-Linux-Win11-Spoof-Kit.tar.gz" -o /tmp/win11-spoof-kit.tar.gz
mkdir -p /tmp/win11-spoof-kit && tar -xzf /tmp/win11-spoof-kit.tar.gz -C /tmp/win11-spoof-kit

bash /tmp/win11-spoof-kit/setup-linux-win11-spoof.sh --base-dir /content/agentveil --install-binaries

pgrep -f '[X]vfb :99' >/dev/null || nohup Xvfb :99 -screen 0 1920x1080x24 -ac -nolisten tcp >/tmp/xvfb.log 2>&1 </dev/null &
sleep 1

DISPLAY=:99 FONTCONFIG_FILE=/content/agentveil/data/win11-fonts.conf \
  nohup /content/agentveil/CloakBrowserManager \
    --no-ui \
    --data-dir /content/agentveil/data \
    --listen 0.0.0.0:18817 >/tmp/agentveil.log 2>&1 </dev/null &

sleep 2 && tail -n 5 /tmp/agentveil.log
```

---

## 4. 方式 C：脱离管理器，独立内核直连 Playwright / Puppeteer

如果你只需要直接跑 `chrome` 暴露 CDP 端口（例如 `9222`）：

```bash
bash /opt/agentveil/launch-win11-kernel.sh \
  --base-dir /opt/agentveil \
  --port 9222 \
  --seed 55993 \
  --timezone America/Los_Angeles \
  --win-size 1920,1080 \
  --proxy http://127.0.0.1:7897
```

脚本已完整预填以下实测通过的核心参数：
- **图形与 WebGPU 兜底**：`--use-gl=angle --use-angle=swiftshader --enable-unsafe-swiftshader --ignore-gpu-blocklist --use-webgpu-adapter=swiftshader --enable-unsafe-webgpu --disable-accelerated-2d-canvas --enable-features=Vulkan`
- **Windows 11 画像**：`--device-platform=windows --device-gpu-spoof-mode=free --device-gpu-vendor="Google Inc. (NVIDIA)" --device-gpu-renderer="ANGLE (NVIDIA, NVIDIA GeForce RTX 3080 Laptop GPU (0x000024DC) Direct3D11 vs_5_0 ps_5_0, D3D11)"`
- **字体隔离**：自动挂载 `FONTCONFIG_FILE=/opt/agentveil/data/win11-fonts.conf`
- **WebRTC 防泄露**：`--force-webrtc-ip-handling-policy=disable_non_proxied_udp`

---

## 5. 实测效果与诚实边界

基于 `v2.4.3` 在纯 Linux（WSL2 无 GPU）下直测 FingerprintJS Pro Playground 的真实结果：

| 检测项 | 纯 Linux 伪装 Win11（本套件） | 说明 |
| :--- | :---: | :--- |
| `virtual_machine`（虚拟机检测） | **PASS (`false`, 0.158)** | SwiftShader WebGPU LUID / DiscreteGPU / 16384 修复生效 |
| WebGL1/2 扩展与参数（D3D11） | **PASS (6/6 精确对齐)** | 含 `WEBGL_debug_shaders` 真实 HLSL |
| 键盘布局哈希（`keyboard_layout`） | **PASS** | 精确对齐 Win11 哈希 `691e3845c85c202a1514b6fd7ef17065` |
| CSS 系统色 / 系统字体 / SAPI 语音 | **PASS** | `rgb(0, 120, 215)` / `Segoe UI` / Microsoft David·Mark·Zira |
| Win11 字体集隔离（140 字体） | **PASS** | Linux 系统字体被 `FONTCONFIG_FILE` 彻底屏蔽 |
| 常规业务站 / Cloudflare / CreepJS / Pixelscan | **PASS** | 绝大多数风控场景可直接通过 |
| FPJS Pro `suspect_score` / `rare_device` | **40 分（`anomaly_score: 1`）** | 受限于 Linux FreeType 与 Windows DirectWrite 的亚像素光栅化底层引擎物理差异 |

> **如果你需要 FPJS Pro 16 分 100% 全绿**：
> - 方案 1：Linux 宿主机选 **原生 Linux 画像（`os: "linux"`）** → 纯 Linux 无卡即可 100% 全绿（无需伪装 Windows）。
> - 方案 2：必须在 Linux 服务器上跑 **真 Windows 11（DirectWrite）全绿** → 直接使用我们已配好的 KVM 方案：[`docs/LINUX_WIN11_KVM_DEPLOY.md`](LINUX_WIN11_KVM_DEPLOY.md) + [`deploy/win11-kvm/docker-compose.yml`](../deploy/win11-kvm/docker-compose.yml)。
