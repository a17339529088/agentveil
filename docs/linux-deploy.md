# Linux 服务器部署与排障指南（x86_64 & ARM64 · `v2.5.2`）

AgentVeil Linux 版采用**管理器 + 独立内核**解耦架构：
- **管理器**：静态零依赖单文件（`CloakBrowserManager-Go-v2.5.2-linux-amd64` / `linux-arm64`），无桌面依赖，自带完整 WebUI、**全景任务视图墙**、**页内零弹窗实时观察与人工接管（支持 WebRTC H.264 与低延迟直连）**、REST API、原生 MCP Server、共享底座省内存模式与内置 Cloudflare Tunnel 公网穿透；
- **浏览器内核**：基于 Debian sysroot 编译的通用 **Chromium 153.0.8010.27** 内核（`CloakBrowser-Kernel-Chromium-153.0.8010.27-v2.5.2-linux-x64.tar.gz` / `linux-arm64.tar.gz`），通吃 Ubuntu 20.04+ / Debian 11+ / Rocky Linux 9 / CentOS Stream 9 / Docker / 无显卡云服务器。

> **🎉 `v2.5.2` 重大升级：日常无头运营已彻底告别 VNC / Xvfb！**
> - 开启 Profile 的**无头模式**后，无桌面 Linux 服务器与 Docker 容器可直接启动并稳定运行，**无需安装和常驻 VNC / noVNC / Xvfb 虚拟桌面**；
> - 需要人工观察或介入时，直接在 Web 控制台点击顶部 **「⊞ 全景墙」** → 点击任意环境即可在页内实时观察、主动接管、中文输入与多标签切换（无显卡服务器自动启用软件 H.264 / 低延迟流，平时不看 0 编码占用）。
> - 仅当极少数站点强制要求非无头有头窗口时，才需要按下方可选步骤启动 `Xvfb :99` + `DISPLAY=:99`。
>
> **✅ 想要 FPJS 全绿？** 请同步阅读 [指纹满绿实战指南（All-Green Guide）](all-green-guide.md)（包含 Linux 原生满绿配置与 Windows 11 核心字体包下载）。

---

## 一、5 分钟一键部署（复制即跑）

### 第 1 步：安装系统依赖与虚拟屏幕 `Xvfb`（首次执行）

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
    google-noto-sans-cjk-ttc xorg-x11-server-Xvfb curl
  ```

### 第 2 步：下载 `v2.5.2` 管理器与内核并放到同一目录

自动识别 `x86_64` / `aarch64` 架构并一键下载解压：

```bash
mkdir -p /opt/agentveil/data && cd /opt/agentveil

ARCH=$(uname -m)
VER="v2.5.2"
if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
  MGR_FILE="CloakBrowserManager-Go-${VER}-linux-arm64"
  KERNEL_FILE="CloakBrowser-Kernel-Chromium-153.0.8010.27-${VER}-linux-arm64.tar.gz"
else
  MGR_FILE="CloakBrowserManager-Go-${VER}-linux-amd64"
  KERNEL_FILE="CloakBrowser-Kernel-Chromium-153.0.8010.27-${VER}-linux-x64.tar.gz"
fi

BASE="https://github.com/a17339529088/agentveil/releases/download/${VER}"
curl -fL "$BASE/$MGR_FILE" -o ./CloakBrowserManager
curl -fL "$BASE/$KERNEL_FILE" -o "./$KERNEL_FILE"

# 解压内核（解压后自动生成 ./browser/chrome）
tar -xzf "./$KERNEL_FILE"

# 赋予执行权限（必做）
chmod +x ./CloakBrowserManager ./browser/chrome ./browser/chrome_crashpad_handler

# 一键校验是否缺少系统动态库（显示 ALL_LIBS_OK 即表示依赖齐全）
ldd ./browser/chrome | grep "not found" || echo "ALL_LIBS_OK"
```

### 第 3 步：一键拉起 `Xvfb :99` + 管理器（兼容普通服务器 & 无 `systemd` 容器）

```bash
# 1) 停止旧实例（如有）
pkill -f "/opt/agentveil/CloakBrowserManager" || true

# 2) 确保 Xvfb :99 虚拟屏幕在运行
pgrep -f "Xvfb :99" >/dev/null || nohup Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp > /opt/agentveil/xvfb.log 2>&1 &
sleep 1

# 3) 启动管理器（若挂了自有域名反代，请加上 --advertise-url https://你的域名）
cd /opt/agentveil && DISPLAY=:99 nohup ./CloakBrowserManager \
  --no-ui \
  --data-dir /opt/agentveil/data \
  --listen 0.0.0.0:18817 \
  > /opt/agentveil/agentveil.log 2>&1 &
sleep 2

# 4) 验证两个进程均已正常运行，并查看首次自动生成的管理员 Token
ps aux | grep -E "Xvfb|CloakBrowserManager" | grep -v grep
echo "=== 管理员登录 Token ==="
cat /opt/agentveil/data/admin_token 2>/dev/null || grep -i "Admin Token" /opt/agentveil/agentveil.log | tail -n 1
```

> **域名反代 / 隧道重要参数**：
> - 如果你通过 Nginx / Caddy / Cloudflare 绑定了公网域名（例如 `https://browser.example.com`），启动命令里请追加：
>   ```bash
>   --advertise-url https://browser.example.com
>   ```
>   这样管理后台签发的 CDP 连接地址与实时画面预览地址会自动使用你的公网域名。
> - **管理员鉴权 Token**：当 `--listen` 绑定非 `127.0.0.1`（如 `0.0.0.0:18817`）时，管理器会自动生成 32 位密钥写入 `/opt/agentveil/data/admin_token`（也可通过环境变量 `AUTH_TOKEN=自定义强密钥` 指定）。打开 `http://<服务器IP>:18817` 输入该 Token 即可登录。

### 第 4 步：访问后台、激活与开启省内存模式

1. **打开 WebUI**：`http://<服务器IP>:18817`（输入第 3 步查到的 `admin_token`）。
2. **激活内核**：在 WebUI **激活设置** 页填入激活码；或将 `license.key` 放入 `/opt/agentveil/data/license.key`（也可通过 `CLOAK_LICENSE_FILE=/path/to/license.key` 指定）。
3. **小内存服务器强烈建议开启「共享底座省内存」**：
   - 在 WebUI **「资源与省内存」** 面板将默认隔离模式切为 **`shared_context`（共享宿主省内存模式）**，最多 10 个独立指纹环境共用 1 个 Chromium 底座，**内存可节省 65%~72%**（8 GB 内存云服务器也能稳跑多环境），同时自动持久化 **Cookie + `localStorage`**，单个 Profile 编辑页也可按需单独切换。

---

## 二、常见排障（99% 的 Linux 问题 1 分钟定位）

| 现象 | 原因 | 解决方法 |
| :--- | :--- | :--- |
| **点击启动环境报错 / 浏览器拉不起来** | `Xvfb :99` 没运行，或启动管理器时没传 `DISPLAY=:99` | 执行 `ps aux \| grep Xvfb` 确认 `Xvfb :99` 存活；重启管理器时务必带 `DISPLAY=:99` |
| **提示找不到内核或权限不足** | `browser/` 未与管理器同目录，或未赋执行权限 | 确认 `/opt/agentveil/browser/chrome` 存在且已 `chmod +x`，或在 WebUI「内核设置」显式指定路径 |
| **反代域名打开后台，但实时画面 / CDP 连不上** | 启动管理器时未传 `--advertise-url` | 启动命令追加 `--advertise-url https://<你的域名>` 并确保反代支持 WebSocket Upgrade |
| **手工启动 `./browser/chrome` 没监听 CDP 端口** | Chromium 136+ 强制要求传非默认 `--user-data-dir`，否则忽略 `--remote-debugging-port` | 务必传 `--user-data-dir=/tmp/prof1`；见 [独立内核对接指南](kernel-cli.md) |
| **`root` 用户手工启动独立内核闪退** | Chromium 在 `root` 下需关闭沙盒 | 官方管理器会自动处理；手工命令行启动请加 `--no-sandbox` |
| **缺 `.so` 共享库报错** | 精简版 Linux 镜像缺少桌面/音频/字体库 | 执行 `ldd ./browser/chrome \| grep "not found"` 并补装第 1 步中的依赖包 |
| **远程机器直连内核 CDP 端口连不上** | Chromium 原生 CDP 默认仅绑定 `127.0.0.1` | 通过管理器内置 **Cloudflare Tunnel**、**局域网暴露** 或 `ssh -L 9222:127.0.0.1:9222 root@<IP>` 访问 |

---

## 三、生产环境 `systemd` 开机自启配置

适合 Ubuntu / Debian / Rocky 等正式服务器（支持崩溃自动拉起与开机自启）：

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
ExecStart=/opt/agentveil/CloakBrowserManager --no-ui --data-dir /opt/agentveil/data --listen 0.0.0.0:18817
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
```

启用并查看实时日志：
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now agentveil
sudo journalctl -u agentveil -f
```

---

## 四、公网安全暴露 MCP / CDP（内置 Cloudflare Tunnel）

无需服务器公网 IP 或手动配置防火墙：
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
