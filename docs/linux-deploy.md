# Linux 服务器与多架构 Docker 部署指南（x86_64 & ARM64）

AgentVeil Linux 版采用**管理器与浏览器内核解耦**架构：
- **管理器**：100% 静态零依赖二进制（`CloakBrowserManager-Go-linux-amd64` / `linux-arm64`），无桌面依赖，自带完整 WebUI、REST API、原生 MCP Server 与内置 Cloudflare Tunnel 公网穿透；
- **浏览器内核**：基于 Debian sysroot 编译的通用 Chromium 153 内核，**一份包通吃 Ubuntu 20.04+ / Debian 11+ / Rocky Linux 9 / CentOS Stream 9 / Docker**。

---

## 方式一：Docker 多架构一键部署（推荐，支持 `amd64` & `arm64`）

### 1. 导入对应架构的离线镜像包
```bash
# x86_64 服务器
docker load -i agentveil-manager-v2.2.8-linux-amd64.tar

# ARM64 服务器（如 AWS Graviton / Oracle ARM / 树莓派 / 国产 ARM 服务器）
docker load -i agentveil-manager-v2.2.8-linux-arm64.tar
```

### 2. 解压独立内核包到宿主机目录
```bash
mkdir -p ./browser ./data
tar -xzf CloakBrowser-Kernel-Chromium-153.0.8010.27-linux-x64.tar.gz -C ./
# 解压后确认存在 ./browser/chrome
```

### 3. 启动容器（内置 `Xvfb` 虚拟屏幕 + 可选 `noVNC` 网页看屏）
```bash
docker run -d \
  --name agentveil \
  --restart unless-stopped \
  --shm-size=2g \
  -p 18817:18817 \
  -p 6080:6080 \
  -e ENABLE_NOVNC=1 \
  -e SCREEN_RESOLUTION=1920x1080x24 \
  -e MANAGER_LISTEN=0.0.0.0:18817 \
  -e CLOAK_LICENSE_FILE=/data/license.key \
  -v "$(pwd)/browser:/app/browser:ro" \
  -v "$(pwd)/data:/data" \
  agentveil/manager:v2.2.8-amd64
```
*(ARM64 服务器将最后一行镜像名改为 `agentveil/manager:v2.2.8-arm64`；若不需要网页看屏，将 `ENABLE_NOVNC=0` 即可省资源。)*

### 4. 访问入口
- **管理器 WebUI**：`http://<服务器IP>:18817`
- **浏览器实时桌面（人工接管/扫码/看画面）**：`http://<服务器IP>:6080/vnc.html`
- **AI MCP 端点**：`http://<服务器IP>:18817/mcp`

---

## 方式二：Linux 裸机直接运行（无 Docker）

### 1. 安装浏览器运行所需系统共享库（首次执行）
- **Ubuntu / Debian**：
  ```bash
  sudo apt-get update && sudo apt-get install -y \
    libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 \
    libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
    libgbm1 libasound2 libpango-1.0-0 libcairo2 libgtk-3-0 xvfb
  ```
- **Rocky Linux 9 / CentOS Stream 9 / AlmaLinux**：
  ```bash
  sudo dnf install -y \
    nss nspr atk at-spi2-atk cups-libs libdrm libxkbcommon libXcomposite \
    libXdamage libXfixes libXrandr mesa-libgbm alsa-lib pango cairo gtk3 xorg-x11-server-Xvfb
  ```

### 2. 解压内核与管理器
```bash
mkdir -p /opt/agentveil && cd /opt/agentveil
tar -xzf CloakBrowser-Kernel-Chromium-153.0.8010.27-linux-x64.tar.gz
chmod +x ./CloakBrowserManager-Go-linux-amd64 ./browser/chrome
```

### 3. 启动管理器（无桌面服务器配合 `xvfb-run`）
```bash
# 后台启动虚拟显示 :99
Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp &

# 启动无头管理器（WebUI + API + MCP）
DISPLAY=:99 \
CLOAK_LICENSE_FILE=/opt/agentveil/data/license.key \
./CloakBrowserManager-Go-linux-amd64 \
  --listen 0.0.0.0:18817 \
  --browser-dir /opt/agentveil/browser
```

> **无桌面排查画面**：如需临时查看远程浏览器界面，可在宿主机装 `x11vnc + novnc` 挂载到 `:99`，平时不看画面时零内存占用。

---

## Linux 激活方式

1. **WebUI 激活（推荐）**：打开 `http://<服务器IP>:18817`，在设置/激活页粘贴激活码并提交。管理器会自动读取 `/etc/machine-id` 绑定设备，将凭证原子写入 `license.key`，并在启动每个 Chromium 内核进程时自动通过 `LOCALCHROMIUM_LICENSE` 注入。
2. **命令行 / 独立内核直连激活**：
   ```bash
   export LOCALCHROMIUM_LICENSE="<你的激活凭证>"
   # 或指定文件路径：
   export CLOAK_LICENSE_FILE="/opt/agentveil/data/license.key"
   ```

---

## 公网安全暴露 MCP（内置 Cloudflare Tunnel）

无需服务器公网 IP 或防火墙开端口：
1. 在 WebUI 的 **网络与公网穿透** 面板开启 **Cloudflare Tunnel**（支持一键下载 `cloudflared`）；
2. 选择需要暴露的范围（如仅勾选 `expose_mcp`，不暴露管理后台 `/api/profiles`）；
3. 复制生成的 **HTTPS 公网地址** 与 **32 位 Bearer Token**，直接填入 Cursor / Claude / Antigravity / OpenClaw 的 MCP 配置即可：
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
