# Linux 服务器部署与 CDP 排查指南（x86_64 & ARM64）

AgentVeil Linux 版采用**管理器与浏览器内核解耦**架构：
- **管理器**：静态零依赖二进制（`CloakBrowserManager-Go-v2.3.4-linux-amd64` / `linux-arm64`），无桌面依赖，自带完整 WebUI、REST API、原生 MCP Server 与内置 Cloudflare Tunnel 公网穿透；
- **浏览器内核**：基于 Debian sysroot 编译的通用 Chromium 153 内核（`CloakBrowser-Kernel-Chromium-153.0.8010.27-*-linux-x64.tar.gz` / `linux-arm64.tar.gz`），通吃 Ubuntu 20.04+ / Debian 11+ / Rocky Linux 9 / CentOS Stream 9 / Docker。

---

## 一、Linux 裸机快速部署（推荐，5 分钟跑通）

### 1. 安装系统共享库与虚拟屏幕（首次执行）
- **Ubuntu 24.04（Noble） / Debian 13+**：
  ```bash
  sudo apt-get update && sudo apt-get install -y \
    libnss3 libnspr4 libatk1.0-0t64 libatk-bridge2.0-0t64 libcups2t64 libdrm2 \
    libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
    libgbm1 libasound2t64 libpango-1.0-0 libcairo2 libgtk-3-0t64 \
    fonts-noto-cjk xvfb ca-certificates curl
  ```
- **Ubuntu 20.04 / 22.04 / Debian 11 / 12**：
  ```bash
  sudo apt-get update && sudo apt-get install -y \
    libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 \
    libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
    libgbm1 libasound2 libpango-1.0-0 libcairo2 libgtk-3-0 \
    fonts-noto-cjk xvfb ca-certificates curl
  ```
- **Rocky Linux 9 / CentOS Stream 9 / AlmaLinux**：
  ```bash
  sudo dnf install -y \
    nss nspr atk at-spi2-atk cups-libs libdrm libxkbcommon libXcomposite \
    libXdamage libXfixes libXrandr mesa-libgbm alsa-lib pango cairo gtk3 \
    google-noto-sans-cjk-ttc xorg-x11-server-Xvfb
  ```

### 2. 下载并放置到同一目录
请确保**管理器二进制**与解压后的 **`browser/`** 目录在同一个文件夹下（以下以 `x86_64` 为例，ARM64 将文件名替换为 `arm64` 即可）：
```bash
mkdir -p /opt/agentveil/data && cd /opt/agentveil

# 解压独立内核包（解压后会生成 ./browser/chrome）
tar -xzf CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.3.4-linux-x64.tar.gz

# 赋予执行权限（必做）
chmod +x ./CloakBrowserManager-Go-v2.3.4-linux-amd64 \
         ./browser/chrome \
         ./browser/chrome_crashpad_handler

# 一键检查是否缺少任何系统动态库（无输出即表示依赖齐全）
ldd ./browser/chrome | grep "not found" || echo "ALL_LIBS_OK"
```

### 3. 启动虚拟屏幕与管理器
无桌面云服务器请先拉起 `Xvfb`（让浏览器以正常有头模式渲染，无需切 `--headless`）：
```bash
# 1) 后台启动虚拟屏幕 :99
Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp &

# 2) 启动管理器（WebUI + API + MCP）
DISPLAY=:99 \
./CloakBrowserManager-Go-v2.3.4-linux-amd64 \
  --no-ui \
  --data-dir /opt/agentveil/data \
  --listen 0.0.0.0:18817
```

> **重要提示（远程监听鉴权 Token）**：
> - 当 `--listen` 绑定非本机地址（如 `0.0.0.0:18817`）时，为防止公网裸奔，管理器会自动生成 32 位管理员密钥并保存到 `/opt/agentveil/data/admin_token`（同时在启动日志中打印）。
> - 打开 `http://<服务器IP>:18817` 时填入该 Token 即可进入管理后台；若只在本机访问（`--listen 127.0.0.1:18817`），则无需 Token。

### 4. 访问入口与激活
- **管理器 WebUI**：`http://<服务器IP>:18817`
- **AI MCP 端点**：`http://<服务器IP>:18817/mcp`
- **激活方式**：
  1. 在 WebUI 的 **激活设置** 页面粘贴激活码并提交；
  2. 或直接把 `license.key` 放到 `/opt/agentveil/data/license.key`（也可通过环境变量 `CLOAK_LICENSE_FILE=/path/to/license.key` 指定），重启后生效。

---

## 二、常见排查：为什么 Linux 上「跑不起来 / CDP 没开出去」？

按下面 5 条逐一核对，99% 的 Linux 问题都能在 1 分钟内解决：

1. **独立启动内核时忘了传 `--user-data-dir`（最常见！）**
   - Chromium 136+（含本版 153）强制安全策略：**不传非默认 `--user-data-dir=<独立路径>` 时，浏览器会直接忽略 `--remote-debugging-port`，拒绝监听 CDP 端口**！
   - 正确独立启动示例见 [独立内核对接指南（Linux）](kernel-cli.md#命令行启动示例linux)。
2. **远程机器直连内核 CDP 端口连不上**
   - Chromium 原生 `--remote-debugging-port` **默认只绑定 `127.0.0.1`**，不会对 `0.0.0.0` 暴露（安全设计）。
   - 如果你的自动化脚本跑在另一台机器上，请使用以下 3 种方式之一访问 CDP：
     - **方式 A（推荐）**：在管理器 WebUI 开启 **公网穿透（Cloudflare Tunnel）** 并勾选 **暴露 CDP**（自动带 Bearer Token 鉴权），或使用管理器的 **局域网暴露**；
     - **方式 B（通过管理器签发远程 CDP 地址）**：启动管理器时加上 `--advertise-url http://<服务器IP>:18817 --allow-client-ips <你的客户端IP/网段>`，通过管理器 API 获取带鉴权的远程 CDP WebSocket 地址；
     - **方式 C（SSH 隧道，免开防火墙端口）**：在本地电脑执行 `ssh -L 9222:127.0.0.1:9222 root@<服务器IP>`，本地脚本直连 `http://127.0.0.1:9222`。
3. **`root` 用户直接启动独立内核闪退**
   - Linux 下使用 `root` 运行 Chromium 必须加 `--no-sandbox`（官方管理器会自动处理，手工命令行启动请务必加上 `--no-sandbox`）。
4. **无桌面服务器未设 `DISPLAY` 或未跑 `Xvfb`**
   - 直接运行 `./browser/chrome` 报错 `Missing X server or $DISPLAY` 时，请确认已执行 `Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp &` 且启动命令前带了 `DISPLAY=:99`。
5. **缺少系统共享库或无执行权限**
   - 执行 `ldd ./browser/chrome | grep "not found"` 检查缺库；
   - 确认已对管理器、`./browser/chrome`、`./browser/chrome_crashpad_handler` 执行 `chmod +x`。

---

## 三、生产环境 `systemd` 后台常驻配置

创建 `/etc/systemd/system/agentveil.service`：
```ini
[Unit]
Description=AgentVeil Browser Manager
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/agentveil
Environment=DISPLAY=:99
ExecStartPre=/bin/sh -c 'pgrep -f "Xvfb :99" >/dev/null || (/usr/bin/Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp &)'
ExecStart=/opt/agentveil/CloakBrowserManager-Go-v2.3.4-linux-amd64 --no-ui --data-dir /opt/agentveil/data --listen 0.0.0.0:18817
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
```
启用并查看日志：
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now agentveil
sudo journalctl -u agentveil -f
```

---

## 四、公网安全暴露 MCP / CDP（内置 Cloudflare Tunnel）

无需服务器公网 IP 或防火墙开端口：
1. 在 WebUI 的 **公网穿透与 MCP 鉴权** 面板开启 **Cloudflare Tunnel**（支持一键下载 `cloudflared`）；
2. 按需勾选 **暴露 MCP** / **暴露 CDP**（默认不暴露管理后台）；
3. 复制生成的 **HTTPS 公网地址** 与 **32 位 Bearer Token**，填入 Cursor / Claude / Antigravity / OpenClaw 即可：
   ```json
   {
     "mcpServers": {
       "cloak-browser": {
         "type": "http",
         "url": "https://<你的隧道域名>/mcp",
         "headers": {
           "Authorization": "Bearer <你的32位Token>"
         }
       }
     }
   }
   ```
