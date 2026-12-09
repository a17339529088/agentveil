# Android 端使用与激活指南（ARM64）

AgentVeil Android 版基于 **Chromium 153 ARM64 内核（`chrome_public_apk`）** 定制，内置设备指纹伪装、移动 GPU（Qualcomm Adreno / ARM Mali）画像与本地授权校验，适合移动端真实环境自动化与多账号隔离。

---

## 1. 安装 APK

1. 从 Releases 页面下载 `CloakBrowser-Chromium-153.0.8010.27-android-arm64.apk`；
2. 通过 `adb` 安装或在手机上直接点击安装：
   ```bash
   adb install -r CloakBrowser-Chromium-153.0.8010.27-android-arm64.apk
   ```

---

## 2. 激活与授权

Android 内核支持两种激活读取方式（按优先级依次读取）：
1. **应用数据目录激活文件（推荐）**：
   - 通过内置 Go 管理器界面输入激活码后，自动写入应用私有目录 `<app_data>/license.key`；
   - 或通过 `adb` 调试写入（需 debuggable/root 环境）。
2. **环境变量注入**：启动进程时设置 `LOCALCHROMIUM_LICENSE=<你的激活凭证>`。

---

## 3. 移动设备指纹与显卡（GPU）画像

- 当 `--device-platform=android` 时，内核会自动匹配一致的移动端硬件画像：
  - **WebGL Vendor / Renderer**：默认按 seed 稳定输出 `Qualcomm` + `Adreno (TM) 750 / 740 / 730 / 660 / 650`，也可配合管理器 `androidPresets` 指定 `Mali-G715` 等移动显卡，避免回退为桌面端 Direct3D11 特征；
  - **UA / Client Hints / 触摸事件 / 屏幕密度**：与 Android 机型参数保持一致。

---

## 4. 局域网与公网 MCP / CDP 远程控制

由于手机端通常没有固定公网 IP，推荐两种远程控制方式：

1. **局域网直连（同 Wi-Fi / USB ADB）**：
   - 通过 ADB 转发手机端管理器或 DevTools 端口到电脑：
     ```bash
     adb forward tcp:18817 tcp:18817
     ```
   - 电脑端 AI 客户端直接连接 `http://127.0.0.1:18817/mcp`。
2. **公网反向穿透（Cloudflare Tunnel）**：
   - 在配套管理器中开启内置 **Cloudflare Tunnel** 并配置 32 位 Bearer Token，手机在 4G/5G/任意 Wi-Fi 下都能把 `/mcp` 端点安全穿透到公网供云端 AI Agent 调用。
