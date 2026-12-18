# Linux 宿主机部署 Windows 11 人格全绿指南（KVM 方案 + 纯 Linux 原生方案）

本文档总结 AgentVeil Chromium 153（v2.4.3+）在 Linux 宿主机上运行 Windows 11 人格的两种生产部署方式与实测分数边界。

---

## 实测对比（FingerprintJS Pro Playground）

| 部署方式 | `virtual_machine` | `anomaly_score` | `rare_device` | `anti_detect_browser` | `suspect_score` |
|---|---|---|---|---|---|
| **方案 A1：Linux KVM（`dockur/windows`）+ GPU/vGPU 直通** | `false` ✅ | `0` ✅ | `false` ✅ | `false` (`0.033`) ✅ | **16（全绿）** |
| **方案 A2：Linux KVM（`dockur/windows`）无物理 GPU** | `false` ✅ | `0` ✅ | `false` ✅ | `true`（仅 3D 软光栅像素差） | **21** |
| **方案 B：纯 Linux x64 原生 Chromium → Win11** | `false` ✅ | `1`（FreeType vs DirectWrite） | `true` | `true` | **40** |

> **核心原因**：
> - 所有 WebGL1/2 扩展参数、WebGPU 适配器（`DiscreteGPU` / `16384` / 去 `ASTC/ETC2`）、`failIfMajorPerformanceCaveat`、`WEBGL_debug_shaders`（HLSL）、`MediaCapabilities.powerEfficient`、CSS 系统色/系统字体、`speechSynthesis` 语音、`keyboard_layout_hash` 均已在内核层对齐，因此 **两种方案均可做到 `virtual_machine: false`**；
> - 真 Windows 11 环境拥有微软原生 **DirectWrite** 字体引擎，可直接消除纯 Linux 上 FreeType 带来的 `anomaly_score: 1` 与 `rare_device: true`；
> - 若宿主机支持 **GPU / vGPU 直通**（VFIO），原生 D3D11 硬件光栅化即可拿到 **16 分全绿**。

---

## 方案 A：Linux KVM（`dockur/windows`）一键部署

### 1. 前置检查（Linux 宿主机）
```bash
# 确认硬件虚拟化与 /dev/kvm 可用
ls -l /dev/kvm
grep -E 'vmx|svm' /proc/cpuinfo | head -n 1
```

### 2. 准备 AgentVeil Windows 内核与 Manager
将构建好的 Windows 版 AgentVeil 放到 `deploy/win11-kvm/oem/`：
```text
deploy/win11-kvm/oem/
  CloakBrowserManager.exe
  browser/
    chrome.exe
    chrome.dll
    ...
```

### 3. 启动 Windows 11 KVM 容器
```bash
cd deploy/win11-kvm
docker compose up -d
```
- 打开浏览器访问 `http://<宿主机IP>:8006` 即可通过 Web VNC 查看 Windows 11 初始化进度（首次会自动下载并安装 Windows 11，约 10–15 分钟）。
- 安装完成后，在 Windows 11 中将 `C:\OEM` 里的 AgentVeil Manager 启动在 `0.0.0.0:18817`：
  ```powershell
  .\CloakBrowserManager.exe --no-ui --listen 0.0.0.0:18817
  ```
- 外部直接通过 `http://<宿主机IP>:18817` 调用 WebUI / REST API / MCP。

### 4. 无 GPU 时的推荐启动参数（Windows 补丁版内核）
```text
--use-gl=angle
--use-angle=swiftshader
--enable-unsafe-swiftshader
--ignore-gpu-blocklist
--use-webgpu-adapter=swiftshader
--enable-unsafe-webgpu
--disable-accelerated-2d-canvas
--disable-spoofing=canvas,clientrects,audio
--device-platform=windows
--device-gpu-spoof-mode=free
--device-gpu-vendor="Google Inc. (NVIDIA)"
--device-gpu-renderer="ANGLE (NVIDIA, NVIDIA GeForce RTX 3080 Laptop GPU (0x000024DC) Direct3D11 vs_5_0 ps_5_0, D3D11)"
```
> 若已开启 VFIO GPU/vGPU 直通，**去掉**前 6 行 SwiftShader 参数，直接走硬件 D3D11 即可 100% 全绿。

---

## 方案 B：纯 Linux x64 原生运行（无 KVM 场景）

若宿主机不支持 KVM，可直接使用已集成 `apply_v243_win11_on_linux.py` 全部 8 项底层补丁的 Linux x64 内核：

1. **必备 Windows 11 字体目录**：通过 `FONTCONFIG_FILE` 指向含 Windows 11 核心字体（`Segoe UI`、`Segoe UI Emoji`、`Calibri`、`Cambria`、`Consolas`、`Times New Roman`、`Arial`、`Agency FB`、`Century`、`Century Gothic`、`Haettenschweiler`、`Leelawadee`、`Lucida Bright`、`Lucida Sans`、`MS Outlook`、`MS Reference Specialty`、`MS UI Gothic`、`Marlett`、`Microsoft Uighur`、`Monotype Corsiva`、`Pristina`、`Segoe UI Light`、`SimHei`）的目录。
2. **推荐启动参数**（配合 `Xvfb :99 -screen 0 1920x1080x24`）：
   ```text
   --use-gl=angle
   --use-angle=swiftshader
   --enable-unsafe-swiftshader
   --ignore-gpu-blocklist
   --use-webgpu-adapter=swiftshader
   --enable-unsafe-webgpu
   --disable-accelerated-2d-canvas
   --enable-features=Vulkan
   --disable-spoofing=canvas,clientrects,audio
   --device-platform=windows
   --device-gpu-spoof-mode=free
   --device-gpu-vendor="Google Inc. (NVIDIA)"
   --device-gpu-renderer="ANGLE (NVIDIA, NVIDIA GeForce RTX 3080 Laptop GPU (0x000024DC) Direct3D11 vs_5_0 ps_5_0, D3D11)"
   ```
3. **验证要点**：
   - `virtual_machine`: `false`
   - `webgl_extensions`: 6 项全匹配 D3D11，`unsupported_extensions: []`
   - `canvas.geometry`: `2179b48bae2d564d33eadf7e35c993d8`
   - `keyboard_layout_hash`: `691e3845c85c202a1514b6fd7ef17065`（与真 Win11 US QWERTY 字节级一致）
