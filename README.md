# Fix: Steam Stuck on Infinite Spinning Logo on Windows 11 26H2 (Build 26300)

[![Windows 11](https://img.shields.io/badge/OS-Windows%2011%2026H2%20(Build%2026300)-0078D6)](#)
[![Steam CEF](https://img.shields.io/badge/Component-steamwebhelper.exe%20(CEF%20126)-1b2838)](#)

> **中文说明在下方** | [Jump to Chinese Guide (中文教程)](#中文教程win11-26h2-steam-一直转圈打不开终极修复)

---

## Symptom

On **Windows 11 Insider Preview 26H2 (Build 26300)**, Steam completes its startup update normally, then hangs forever on the blurred game-cover splash screen with a spinning blue circle around the Steam logo.

Standard troubleshooting steps—clearing `htmlcache`/`appcache`, reinstalling Steam, resetting Winsock/DNS, or switching network proxies/accelerators—**do not fix it**.

## Root Cause

Inspecting `<SteamPath>\logs\cef_log.txt` and Windows Event Viewer (`Application`, Event ID `1000`) shows that `steam.exe` itself is healthy and connected, while `steamwebhelper.exe` (Chromium/CEF 126, `libcef.dll`) is trapped in an infinite 10-second crash loop:

```text
ERROR:gpu_process_host.cc(1002)] GPU process exited unexpectedly: exit_code=-1073741515
WARNING:gpu_process_host.cc(1436)] The GPU process has crashed 9 time(s)
FATAL:gpu_data_manager_impl_private.cc(449)] GPU process isn't usable. Goodbye.
```

- Exit code `-1073741515` (`0xC0000135` / `STATUS_DLL_NOT_FOUND`) occurs inside the sandboxed Chromium GPU child process (`--type=gpu-process`), causing `libcef.dll` to abort with `0x80000003`.
- Because `steam.exe` restarts `steamwebhelper.exe` every ~10 seconds, the login UI never finishes loading.

## Quick Fix (1 Minute — Keeps All Games)

### Option 1: Manual Shortcut Edit (Recommended)
1. Press **`Ctrl + Shift + Esc`** to open Task Manager and end all `Steam` / `steamwebhelper` processes.
2. Right-click your **Steam** desktop shortcut → **Properties**.
3. In the **Target** field, add a space at the end and append:
   ```text
   -no-cef-sandbox -cef-disable-gpu
   ```
   Example:
   ```text
   "C:\Program Files (x86)\Steam\steam.exe" -no-cef-sandbox -cef-disable-gpu
   ```
4. Click **Apply** → **OK** (approve the Administrator prompt if asked, since Steam's default shortcut lives in `C:\Users\Public\Desktop\Steam.lnk`).
5. Launch Steam from the shortcut — the login window will appear immediately.

### Option 2: PowerShell Helper Scripts
- **Check if you have the exact same issue (read-only)**: run [`diagnose-steam.ps1`](./diagnose-steam.ps1).
- **Auto-patch all Steam shortcuts** (User Desktop, Public Desktop, and Start Menu): run [`fix-steam-shortcut.ps1`](./fix-steam-shortcut.ps1) as Administrator.

## How to Revert Later
Once a future Windows 11 26H2 build or Steam CEF update resolves the GPU sandbox conflict, simply remove `-no-cef-sandbox -cef-disable-gpu` from the shortcut's **Target** field.

---

## 中文教程：Win11 26H2 Steam 一直转圈打不开终极修复

### 现象
在 **Windows 11 26H2 预览版（Build 26300）** 上，Steam 更新完成后，一打开就永远卡在**模糊背景 + 中间蓝色转圈**，无法进入登录界面。清缓存、重装 Steam、重置网络、换加速器均无效。

### 原因
查看 `<Steam安装目录>\logs\cef_log.txt` 和 Windows 事件查看器（`Application`，事件 ID `1000`）可以发现：
- Steam 主程序和网络其实都正常；
- 真正出问题的是内置浏览器 `steamwebhelper.exe`（Chromium 126 / `libcef.dll`）：在 Win11 26300 沙盒环境下，GPU 子进程 0.15 秒内连续崩溃 9 次（退出码 `-1073741515` / `0xC0000135`），最终报错 `GPU process isn't usable. Goodbye.`，每 10 秒重启崩溃一次，导致登录界面永远画不出来。

### 1 分钟永久解决（不删游戏、不丢存档）
1. 按 **`Ctrl + Shift + Esc`** 打开任务管理器，结束所有 `Steam` 相关进程。
2. 右键桌面上的 **Steam 快捷方式** → **属性**。
3. 在 **目标（Target）** 栏末尾**加一个空格**，粘贴以下参数：
   ```text
   -no-cef-sandbox -cef-disable-gpu
   ```
4. 点 **应用 → 确定**（Steam 默认快捷方式位于公共桌面 `C:\Users\Public\Desktop\Steam.lnk`，若弹出管理员权限提示点「继续/是」即可）。
5. 重新双击 Steam 图标即可正常弹出登录界面。

> 也可以直接下载本仓库的 [`diagnose-steam.ps1`](./diagnose-steam.ps1)（只读日志检测）或 [`fix-steam-shortcut.ps1`](./fix-steam-shortcut.ps1)（自动查找注册表中的 Steam 路径并批量修复桌面与开始菜单快捷方式）。
