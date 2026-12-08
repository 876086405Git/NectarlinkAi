# PC 远程协助（对标 UU 远程）完整方案

> 版本：2026-12-09 | 基线 commit `ccd93e5` | 评估依据：本机代码阅读 + 实测

---

## 一、现状盘点

### 1.1 已经有的（四件事有三件半）

| 能力 | 状态 | 实现位置 | 规模 |
| :--- | :--- | :--- | :--- |
| **被控端屏幕捕获 + 编码** | ✅ 完整 | `desktop/app/src/pc_mirror.rs` | 5856 行 |
| **被控端输入注入** | ✅ 完整 | `pc_mirror.rs:312` `inject()` → `desktop/app/src/win/input.rs` | 965 行 |
| **NAT 穿透 / 中继** | ✅ 完整 | iroh 1.3（QUIC + 打洞 + relay） | 依赖库 |
| **PC ↔ PC 配对** | ✅ 完整 | `docs/guide/pc-to-pc.md`，双 PC 配对/传文件/剪贴板 | — |
| **主控端（PC 上看另一台 PC）** | ❌ **缺失** | 现有 `mirror.rs` 是**手机端**解码器 | 3908 行 |

### 1.2 逐项确认（都有代码证据）

**① 捕获 + 编码**：`pc_mirror.rs` 头部注释写明：

```
//! Shares the PC's display with a paired phone over `mirror` / `video` (session 0).
//! Encodes H.264 or HEVC using Media Foundation on Windows and FFmpeg or OpenH264
//! on Linux, and handles remote touch, keyboard, and pointer input.
```

- Windows：Media Foundation 硬编（H.264 / HEVC）
- Linux：FFmpeg / OpenH264
- 已有 GPU 编码器选择、失败回退、关键帧请求、编码器记忆等成熟逻辑（测试覆盖 30+ 用例）

**② 输入注入**：`pc_mirror.rs:312`：

```rust
/// Injects touch, scroll, key, or text input from a phone viewing the PC screen.
```

下游是 `win/input.rs`，用 Windows `SendInput` API：

```rust
use windows::Win32::UI::Input::{
    INPUT_MOUSE, KEYBD_EVENT_FLAGS, KEYBDINPUT, KEYEVENTF_EXTENDEDKEY, KEYEVENTF_KEYUP,
    KEYEVENTF_UNICODE, MAPVK_VK_TO_VSC, MOUSE_EVENT_FLAGS, MOUSEEVENTF_ABSOLUTE,
    MOUSEEVENTF_VIRTUALDESK, MOUSEEVENTF_WHEEL, MOUSEINPUT, MapVirtualKeyExW, SendInput,
};
```

- 支持鼠标绝对坐标（`MOUSEEVENTF_ABSOLUTE` + `MOUSEEVENTF_VIRTUALDESK`，多屏正确）
- 支持 Unicode 输入（`KEYEVENTF_UNICODE`，中文可用）
- Linux 走 `RemoteDesktopPortal`（`linux/screen_portal.rs:107`）

**③ NAT 穿透 / 中继**：iroh 1.3，ADR-0003 记录。本轮刚修好：

- relay 路径心跳超时 3s → 8s（避免跨境误判断线）
- relay 路径码率 8 Mbps → 2 Mbps、1920 → 1280、60 → 30 fps

**④ PC ↔ PC 配对**：`docs/guide/pc-to-pc.md` 明确写了双 PC 配对流程（6 位码核对），以及传文件、剪贴板同步。

### 1.3 缺口的准确定义

**缺的不是「能不能传画面」，而是「PC 作为主控端」这一层。**

现有链路是单向的：

```
被控 PC（pc_mirror：捕获+编码+注入）──→ 手机（mirror.rs：解码+渲染+发输入）
```

要变成：

```
被控 PC（pc_mirror：不变）──→ 主控 PC（pc_viewer：新增）
```

`mirror.rs` 里的解码、渲染、输入采集逻辑**大部分可以复用**，但它是为手机写的（触摸手势、移动端 UI 假设），需要抽出一个桌面版。

---

## 二、三条路线完整对比

### 路线 A：复用现有镜像通道（推荐）

**核心思路**：被控 PC 跑现成的 `pc_mirror`，主控 PC 新增 `pc_viewer.rs` 做解码渲染 + 输入回传。

| 维度 | 内容 |
| :--- | :--- |
| **改动点** | ① `core`：`mirror.rs` 加「PC 请求看 PC」入口（对称于现有 `start_pc_mirror`）② `desktop`：新增 `pc_viewer.rs`（约 1500-2000 行）③ `desktop`：`pc_mirror.rs` 放宽「允许谁看」的判断④ QML：新增远程协助页面⑤ 设置：加开关与授权流程 |
| **开发量** | **P0 约 2 周**，P1 +1 周，P2 +1-2 周 |
| **体验** | 局域网 30-60 ms，relay 150-300 ms；画质取决于码率档 |
| **风险** | 低。全部复用已验证的编解码与传输栈 |
| **协议改动** | **零**：`MirrorStart` / `OP_VIDEO` / `RemoteInput` 都已存在 |

### 路线 B：内嵌 RDP / VNC

| 维度 | 内容 |
| :--- | :--- |
| **改动点** | ① 引入第三方库（FreeRDP / libvncclient）② 被控端开系统 RDP（**Windows 家庭版没有 RDP 服务端**）③ 认证/配对要重做一套，与 iroh 的身份体系割裂④ 跨平台（macOS/Linux）要分别处理 |
| **开发量** | 约 2-3 周（但只覆盖 Windows Pro） |
| **体验** | RDP 局域网很好；但**与 Weavela 的设备配对、权限模型完全割裂**，用户要管两套凭据 |
| **风险** | 中高：家庭版不可用、安全模型重做、与现有产品体验不一致 |

### 路线 C：换 WebRTC

| 维度 | 内容 |
| :--- | :--- |
| **改动点** | ① 换掉 iroh 传输层（ADR-0003 推翻）② 重做穿透/中继/认证③ 现有所有功能（文件、剪贴板、通知、通话）都要跟着迁移 |
| **开发量** | **2-3 个月** |
| **体验** | WebRTC 视频栈成熟，但**放弃 iroh 已有的打洞 + relay + 端到端加密** |
| **风险** | 高：推翻已稳定的传输层，回归风险巨大 |

### 为什么推荐 A

| 理由 | 说明 |
| :--- | :--- |
| **底层四件事已全有** | 捕获、编码、注入、穿透都不缺，缺的只是「PC 当主控」的解码渲染层 |
| **协议零改动** | `MirrorStart`/`OP_VIDEO`/`RemoteInput` 都是现成的，`session` 字段可区分会话类型 |
| **不碰 Android** | PC↔PC 功能完全不经过手机，AIDL/proguard 零影响 |
| **风险最低** | 复用的是已被 30+ 测试覆盖的编解码栈 |
| **增量改造** | 不改变现有「PC→手机」镜像的任何行为 |

---

## 三、路线 A 落地拆解

### 3.1 模块划分

```
core/nectarlink-protocol/     不改（MirrorStart/OP_VIDEO/RemoteInput 已存在）
core/nectarlink-core/         mirror.rs 加 PC→PC 会话入口（约 100-200 行）
desktop/app/src/
  pc_viewer.rs      【新增】主控端：收流 → 硬解 → 渲染 → 输入回传（1500-2000 行）
  pc_mirror.rs      【微调】放宽「允许谁看」的权限判断（约 20 行）
  win/h264.rs       【复用】现有 H.264 解码器
  win/input.rs      【复用】现有输入注入（在被控端）
  qml/pages/RemoteAssistPage.qml   【新增】会话窗口
```

### 3.2 协议复用方式（零改动）

| 现有消息 | 复用方式 |
| :--- | :--- |
| `MirrorStart` | 主控 PC 发起时，`session` 用新值（如 `100`）标识「PC 看 PC」；旧版本收到未知 session 会当作未知会话忽略，不崩 |
| `OP_VIDEO` | 视频帧通道不变，`pc_mirror` 已经在用 |
| `RemoteInput` | 主控 PC 发 `Touch`/`Scroll`/`Key`/`Text`，被控端 `pc_mirror.rs:346` 的 `inject()` 已经在处理 |
| `MirrorStart.session` | 现有 `MIRROR_SCREEN = 0`；PC 视角用独立值，不冲突 |

**关键**：`pc_mirror.rs` 的 `inject()` 签名不需要改——它接收的就是 `MirrorInput`，与「谁发的」无关。

### 3.3 与 pc_mirror.rs 的对接方式

```
主控 PC                          被控 PC
  │                                │
  │ ① MirrorStart{session:100}    │
  ├───────────────────────────────►│
  │                                │ pc_mirror 启动捕获+编码
  │ ② OP_VIDEO 视频帧              │
  │◄───────────────────────────────┤
  │ pc_viewer 硬解 + 渲染           │
  │                                │
  │ ③ RemoteInput{touch/key}      │
  ├───────────────────────────────►│
  │                                │ inject() → SendInput
```

**只需两处对接**：
1. `pc_mirror.rs` 的入口加一个「允许 PC 类型设备」的分支（现在可能只允许手机）
2. `core/mirror.rs` 加一个 `start_pc_view(target_device)` 的公开方法

---

## 四、兼容性确认（全部无需改动）

| 项目 | 是否需要改 | 原因 |
| :--- | :---: | :--- |
| **AIDL**（`android/app/src/main/aidl/`） | ❌ **不改** | PC↔PC 功能完全在 `desktop` 与 `core`，不经过 Android |
| **proguard `app.nectarlink.services.**`** | ❌ **不改** | AIDL 契约没变，R8 规则不用动 |
| **Android 端代码** | ❌ **不改** | 手机端不参与 PC 远程协助 |
| **协议** | ❌ **不改** | `MirrorStart`/`OP_VIDEO`/`RemoteInput` 都已存在 |
| **现有 PC→手机镜像** | ❌ **不改** | 新增分支不影响原路径 |
| **`win/input.rs`** | ❌ **不改** | 被控端注入逻辑完全复用 |
| **`win/h264.rs`** | ❌ **不改** | 主控端解码完全复用 |

**唯一要动的是 `desktop` 与 `core` 的少量代码 + 新页面。**

---

## 五、难点与缓解

### 5.1 延迟

| 场景 | 目标 | 现状基础 |
| :--- | :--- | :--- |
| UU 远程体感 | **≤ 80 ms** | 参考基准 |
| 局域网 | **30-60 ms** | 现有镜像链路已验证 |
| relay 路径 | **150-300 ms** | 本轮已降码率到 2 Mbps/30fps |

**缓解**：

| 手段 | 效果 |
| :--- | :--- |
| 主控端硬件解码 | 复用 `win/h264.rs`，DXVA 硬解 |
| 零拷贝渲染 | 解码后直接送 Qt 纹理，不做 CPU 中转 |
| relay 降码率 | 已实现（2 Mbps / 30 fps / 1280） |
| 输入优先 | 控制通道与视频通道分离，输入不被视频阻塞 |
| 帧率自适应 | 参考现有 `adaptive` 机制（`mirror.rs` 已有 `Quality::Adaptive`） |

### 5.2 画质

| 问题 | 缓解 |
| :--- | :--- |
| 文字/代码场景低码率会糊 | 加「**清晰优先**」档：降帧率（30→15）保码率（2→4 Mbps） |
| 高 DPI 屏幕 | 按物理像素捕获，不做缩放 |
| H.265 可选 | 现有 `pc_mirror` 已支持 HEVC，主控端可协商 |

**档位设计**：

| 档位 | 码率 | 帧率 | 分辨率 | 场景 |
| :--- | ---: | ---: | :--- | :--- |
| 流畅优先 | 2 Mbps | 30 | 1280 | relay / 弱网 |
| 均衡（默认） | 4 Mbps | 30 | 1920 | 局域网 |
| 清晰优先 | 6 Mbps | 15 | 原始分辨率 | 看代码/文档 |

### 5.3 安全（⭐ P0 必做）

**远程控制是高风险能力，安全设计不能留到后面补。**

| 要求 | 实现 |
| :--- | :--- |
| **被控方明确同意** | 每次会话必须弹窗确认，显示「谁在请求、来自哪个设备」，用户点「允许」才建立 |
| **一次性授权** | 授权只对本次会话有效，不记住（或提供「记住 N 分钟」选项） |
| **常驻提示** | 被控端屏幕边缘显示「**Weavela 正在被远程控制**」浮层，不可隐藏 |
| **一键中断** | 被控端随时可按 `Esc` 或点浮层按钮终止，立即断开 |
| **复用现有开关** | 复用 `core/config.rs:623` 的 `remote_input` 权限模型 |
| **审计** | 记录每次会话的开始/结束时间、主控设备 ID，可在设置里查看 |

**现有基础**：`core/nectarlink-cli/src/main.rs:5104` 已有提示文案：

```
"{}: asked to control mouse and keyboard (allow with: nectarlink toggle {} remote_input on)"
```

说明权限模型已经存在，只需接到 GUI。

### 5.4 UAC 安全桌面限制

| 现象 | 原因 | 处理 |
| :--- | :--- | :--- |
| UAC 弹窗（提权确认）抓不到画面 | Windows 安全桌面（Secure Desktop）是独立桌面，普通进程无法捕获 | **明确告知用户**：遇到 UAC 需要自己在本机点 |
| Ctrl+Alt+Del 画面 | 同上，Winlogon 桌面 | 同上 |
| 提权窗口内的点击无效 | `SendInput` 在低完整性进程无法注入高完整性窗口 | 文档说明限制 |

**这三点无法绕过**（除非安装为服务 + 提权，那是另一个量级的复杂度与安全风险）。

### 5.5 其他

| 难点 | 缓解 |
| :--- | :--- |
| 多显示器 | `win/input.rs` 已用 `MOUSEEVENTF_VIRTUALDESK`，坐标覆盖全部显示器；`pc_mirror.rs:2570` 已有物理屏幕尺寸逻辑 |
| 高 DPI 缩放 | 按物理像素处理，坐标用归一化 0..1 |
| 剪贴板双向 | 现有剪贴板同步已可用，接进来即可（P2） |
| 文件拖拽 | 现有文件传输已可用（P2） |

---

## 六、分阶段计划

### P0：最小可用（2 周）

| 任务 | 产出 |
| :--- | :--- |
| `pc_viewer.rs` 骨架 | 能接收视频流并显示窗口 |
| 硬解接入 | 复用 `win/h264.rs`，DXVA 解码 |
| 输入回传 | 鼠标移动/点击/滚轮 + 键盘，坐标映射 |
| 权限弹窗 | 被控端确认 + 常驻提示 + 一键中断 |
| `pc_mirror.rs` 放宽 | 允许 PC 类型设备请求 |
| 局域网验证 | 两台 PC 同网段实测 |

**验收标准**：两台 PC 在同一局域网，主控端能看到被控端屏幕并操作鼠标键盘，延迟 ≤ 60 ms。

### P1：可用（+1 周）

| 任务 | 产出 |
| :--- | :--- |
| relay 路径适配 | 远程（跨网络）可用 |
| 断线重连 | 网络抖动自动恢复 |
| 码率档位 | 流畅/均衡/清晰三档 |
| 会话记录 | 设置里可查看历史 |

**验收标准**：跨网络（走 relay）可用，延迟 ≤ 300 ms，断网 10 秒内自动重连。

### P2：好用（+1-2 周）

| 任务 | 产出 |
| :--- | :--- |
| 多显示器切换 | 可选择控制哪块屏 |
| 剪贴板双向 | 复制粘贴跨机器 |
| 文件拖拽 | 拖文件到窗口即传 |
| 画质/性能监控 | 显示实时延迟与码率 |

---

## 七、风险登记

| 风险 | 等级 | 缓解 |
| :--- | :--- | :--- |
| 安全设计不到位导致滥用 | **高** | P0 就做进「明确同意 + 常驻提示 + 一键中断」 |
| relay 延迟过高影响体验 | 中 | 已降码率；后续支持自建 relay |
| 编码器兼容性（某些 GPU） | 中 | 复用现有回退链（H.264 → 软编） |
| 多屏坐标映射错误 | 中 | 复用现有 `VIRTUALDESK` 逻辑，实测验证 |
| UAC 场景用户困惑 | 低 | 文档明确说明限制 |

---

## 八、结论

**推荐路线 A，先做 P0（2 周）。**

- 底层四件事（捕获、编码、注入、穿透）**项目里全都有**，且已被 30+ 测试覆盖
- 协议**零改动**，AIDL / proguard / Android 端**零影响**
- 缺的只是「PC 当主控」的解码渲染 + 输入回传，约 1500-2000 行新代码
- 比引 RDP/VNC（体验割裂、家庭版不可用）或换 WebRTC（2-3 月、推翻传输层）都划算

**最大风险不是技术，是安全设计。** 远程控制必须让被控方有清晰知情与控制权，这要在 P0 就做进去。
