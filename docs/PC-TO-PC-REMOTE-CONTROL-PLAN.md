# PC → PC 远程控制：实现计划

> 2026-12-09 | 基线 `0b2dfab` | 目标：两台 PC 之间看屏幕 + 控鼠标键盘

---

## 零、重要修正：协议和 core 已经完全支持，只缺桌面端 UI

读完代码后，结论比预期乐观得多。**不需要新增任何协议消息，也不需要改 core 的授权逻辑。**

### 已核实的事实（逐条有代码证据）

| 层 | 状态 | 证据 |
| :--- | :--- | :--- |
| 协议消息 | ✅ 完整 | `messages.rs` `MirrorStart` / `OP_VIDEO` / `RemoteInput`（Move/Button/Scroll/Text/Key） |
| 主控端发请求 | ✅ 完整 | `node.rs:4258` `mirror_start()`，**不限制请求方角色** |
| 被控端响应 | ✅ 完整 | `mirror.rs:736` `None if desktop => pc_mirror_allowed(shared, &peer)` |
| 被控端输入注入 | ✅ 完整 | `pc_mirror.rs:312` `inject()` → `win/input.rs` `SendInput` |
| 被控端授权弹窗事件 | ✅ 完整 | `events.rs:251` `PcMirrorRequested { device, options }` |
| 一次性会话授权 | ✅ 完整 | `node.rs:3608` `set_pc_mirror_session_allowed()` |
| H.264 硬解 | ✅ 完整 | `win/h264.rs` `Decoder::new_gpu()` / `decode()` |
| **PC 主控端 UI** | ❌ **缺** | `desktop/app/src/mirror.rs:1274` `start()` 是「手机端」渲染路径 |

### 关键推演：PC-A 请求 PC-B 屏幕

```
【PC-A 主控端】mirror::start()，is_local_desktop(A) = true
  allowed = shared.toggle_on(peer=B, TOGGLE="mirroring")   // B 的 mirroring，默认 true
  → 发 MIRROR_START

【PC-B 被控端】handle() MIRROR_START，is_local_desktop(B) = true
  allowed = pc_mirror_allowed(shared, peer=A)              // 默认 false
  → 未授权 → emit(PcMirrorRequested) → B 弹窗 → 用户同意
  → 授权后 → pc_mirror 启动捕获 + 编码 → OP_VIDEO 回传
```

**两端逻辑都通。缺的是 A 端「发起 + 收流 + 渲染 + 采集输入」这套 UI。**

---

## 一、现状盘点

| 能力 | 状态 | 位置 | 规模 |
| :--- | :--- | :--- | :--- |
| 被控端捕获 + 编码 | ✅ | `pc_mirror.rs`（H.264/HEVC，Media Foundation / FFmpeg） | 5856 行 |
| 被控端输入注入 | ✅ | `pc_mirror.rs:312` → `win/input.rs`（`SendInput`） | 965 行 |
| 主控端解码 | ✅ | `win/h264.rs`（DXVA 硬解） | 约 900 行 |
| 主控端收流 + 渲染 | ⚠️ 有，但面向手机 | `mirror.rs`（`MirrorWindow.qml`） | 3908 行 |
| NAT 穿透 / 中继 | ✅ | iroh 1.3，`RelayMode::Custom` | 依赖库 |

**缺口精确定义**：`mirror.rs::start()` 已经能发起请求、收流、硬解、渲染 —— 但它绑定的是「手机」语义（`Window::screen(device)`、手机专属的 app 窗口列表、触摸手势）。

要做的是：**新增一个 PC 视角的主控窗口**，复用底层收流/解码，换掉 UI 层。

---

## 二、实现步骤

### 第 1 步：确认协议零改动（已核实）

| 消息 | 用途 | 改动 |
| :--- | :--- | :--- |
| `MirrorStart` | 主控 PC 发起 | ❌ 不改 |
| `OP_VIDEO` | 视频帧 | ❌ 不改 |
| `RemoteInput` | 主控发回输入 | ❌ 不改 |
| `mirror_keyframe` | 请求关键帧 | ❌ 不改 |
| `PcMirrorRequested` | 被控端弹窗事件 | ❌ 不改 |

**会话类型**：`MirrorStart.session` 现用 `MIRROR_SCREEN = 0`。PC→PC 可继续用 0（语义就是「整屏」），无需新值。

### 第 2 步：core 层 —— 只加一个便利方法

**文件**：`core/nectarlink-core/src/node.rs`

现有 `mirror_start(peer, options)` 已经够用。可选新增：

```rust
/// Asks a paired PC for its screen, for remote assistance.
pub async fn remote_assist_start(&self, peer: DeviceId, options: MirrorStart) -> Result<()> {
    self.mirror_start(peer, options).await
}
```

**这不是必需的** —— 直接调 `mirror_start` 即可。我倾向**不加**，减少改动面。

### 第 3 步：desktop 层 —— 新增 PC 主控窗口

**新增文件**：`desktop/app/src/pc_viewer.rs`

| 职责 | 复用 | 新增 |
| :--- | :--- | :--- |
| 发起请求 | `node.mirror_start()` | 组装 `MirrorStart` |
| 收流 | `mirror.rs` 的 `receive` 逻辑 | 独立 sink |
| 硬解 | `win/h264.rs` `Decoder` | — |
| 渲染 | `MirrorWindow.qml` 结构 | 新的 PC 视角窗口 |
| 采集鼠标 | — | Qt 鼠标事件 → `RemoteInput::Move/Button/Scroll` |
| 采集键盘 | — | Qt 键盘事件 → `RemoteInput::Key/Text` |
| 发回输入 | `node.mirror_input()` | — |

**新增文件**：`desktop/app/src/bridge/viewer.rs`（QML 绑定层）

**新增文件**：`desktop/app/qml/pages/RemoteAssistWindow.qml`

- 全屏画面 + 顶部工具栏（断开、画质、全屏）
- 被控端提示条（「正在被 X 控制」+ 一键中断）

### 第 4 步：被控端授权 UI

**改动**：`desktop/app/qml/` 新增授权弹窗组件

| 场景 | UI | 行为 |
| :--- | :--- | :--- |
| 收到 `PcMirrorRequested` | 弹窗：「{设备名} 请求查看并控制此电脑」 | 允许 → `set_pc_mirror_session_allowed(peer, true)` |
| 会话中 | 屏幕边缘常驻提示条 | 一键中断 → `set_pc_mirror_session_allowed(peer, false)` + `mirror_stop` |
| `pc_mirror` toggle 已开 | 不弹窗 | 仍显示常驻提示（透明告知） |

**关键**：`PcMirrorRequested` 事件已经在 `mirror.rs:741` 发出来了，UI 只需订阅。

### 第 5 步：设置项

**文件**：`desktop/app/src/bridge/prefs.rs`

复用现有 `pc_mirror` toggle（默认 false，`features.rs:390`）。**无需新增设置项。**

---

## 三、改动点清单

| # | 文件 | 类型 | 改动 | 行数估计 |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `desktop/app/src/pc_viewer.rs` | **新增** | 主控端全链路（收流/解码/渲染/输入） | +1200 |
| 2 | `desktop/app/src/bridge/viewer.rs` | **新增** | QML 绑定层 | +350 |
| 3 | `desktop/app/qml/pages/RemoteAssistWindow.qml` | **新增** | 远控窗口 | +280 |
| 4 | `desktop/app/qml/components/RemoteAssistPrompt.qml` | **新增** | 授权弹窗 + 常驻提示条 | +180 |
| 5 | `desktop/app/src/lib.rs` | 修改 | 注册新模块 | +3 |
| 6 | `desktop/app/src/bridge/mod.rs` | 修改 | 注册 bridge | +2 |
| 7 | `desktop/app/qml/pages/HomePage.qml` | 修改 | PC 设备页加「远程控制」入口 | +40 |
| 8 | `desktop/app/src/events.rs` | 修改 | 订阅 `PcMirrorRequested` 转发给 QML | +30 |

**合计**：约 2085 行新增，其中核心逻辑 1200 行。

**core / protocol / android 全部零改动。**

---

## 四、安全模型（严格沿用，零改动）

| 要求 | 实现 | 改动 |
| :--- | :--- | :--- |
| 端到端 TLS 1.3 | `tls.rs` `provider()` | ❌ 不改 |
| X25519MLKEM768 | `tls.rs:22` 首选协商 | ❌ 不改 |
| 双向 Ed25519 | 配对时完成 | ❌ 不改 |
| 中继只转发密文 | `RelayMode::Custom`（`node.rs:6322`） | ❌ 不改 |
| `away_mode` 默认 false | `config.rs:140` | ❌ 不改 |
| `pc_mirror` 默认 false | `features.rs:390` | ❌ 不改 |

### 存储/文件访问的双开关（要求 3）

**远控不新增任何文件访问路径。**

| 核实项 | 结果 |
| :--- | :--- |
| `pc_mirror.rs` `inject()` 是否碰文件 | ❌ 只做 `SendInput`（鼠标键盘） |
| `OP_VIDEO` 是否传输文件 | ❌ 只传 H.264 帧 |
| 远控是否绕过 `storage`/`remote_files` | ❌ 不涉及文件系统 |

**结论**：远控功能与存储/文件访问**完全正交**。走中继时的 `storage` 拦截逻辑（`security-model.md:99`）不受影响，继续生效。

### 授权模型（三层）

| 层 | 机制 | 默认 |
| :--- | :--- | :--- |
| 设备级 | `pc_mirror` toggle | **false**（需手动开） |
| 会话级 | `pc_mirror_sessions` 一次性授权 | 每次弹窗 |
| 中继路径 | 沿用现有额外限制 | 自动 |

**默认行为**：任何 PC 首次请求远控，被控端必须弹窗明确同意。

---

## 五、关键技术决策

### 决策 1：为什么复用 mirror 通道

| 复用 | 新建协议 |
| :--- | :--- |
| ✅ 编解码、拥塞控制、关键帧、自适应码率全现成 | ❌ 全部重写 |
| ✅ 协议零改动 | ❌ 要加版本协商 |
| ✅ 加密/中继天然沿用 | ❌ 要重新接 |
| ✅ core 授权逻辑已通 | ❌ 要重做 |

### 决策 2：输入坐标映射

**问题**：主控窗口任意大小，被控端屏幕固定分辨率。

**方案**：用 `RemoteInput::Move { dx, dy }` 相对位移（`messages.rs:4408` 注释：*Relative pointer motion in logical pixels*）。

```
主控端：鼠标移动 → 相对位移 → RemoteInput::Move
被控端：SendInput(RELATIVE) → 光标移动
```

**优势**：不需要知道被控端分辨率，天然支持多屏。

**注意**：`win/input.rs` 的 `absolute()` 用于绝对定位，远控用相对更稳（但需确认被控端不锁光标）。

### 决策 3：画质档位（复用现有）

| 档位 | 码率 | 帧率 | 分辨率 | 场景 |
| :--- | ---: | ---: | :--- | :--- |
| 流畅 | 2 Mbps | 30 | 1280 | 中继/弱网 |
| 均衡 | 8 Mbps | 60 | 1920 | 局域网（默认） |
| 清晰 | 20 Mbps | 60 | 4096 | 看代码 |

**中继自动降级**：`screen_options(quality, on_relay=true)` 已实现 1280/2Mbps/30fps（`ab1e4dd`）。

---

## 六、难点与风险

| 难点 | 影响 | 缓解 |
| :--- | :--- | :--- |
| **相对鼠标体验** | 远程光标与本地光标位置可能不一致 | 首次进入时对齐；提供绝对定位模式开关 |
| **多显示器** | 被控端多屏时主控端看到哪块 | 复用 `mirror_displays()` 让用户选 |
| **键盘修饰键** | Ctrl/Alt/Shift 跨机器映射 | `RemoteInput::Key { key, mods }` 已有 |
| **中文输入** | IME 组合状态 | `RemoteInput::Text`（Unicode 直传） |
| **UAC 安全桌面** | 提权窗口抓不到也点不了 | 明确告知限制，无法绕过 |
| **延迟** | 局域网 30-60ms，中继 150-300ms | 硬解 + 零拷贝；中继降码率 |
| **隐私** | 被控方必须知情 | 常驻提示 + 一键中断（P0 就做） |

---

## 七、分阶段计划

### P0：最小可用（2 周）

| 任务 | 验收 |
| :--- | :--- |
| `pc_viewer.rs` 骨架：发起 + 收流 | 能收到视频帧 |
| 硬解 + 渲染窗口 | 能看到被控端画面 |
| 鼠标控制 | 移动/左键/右键/滚轮可用 |
| 键盘控制 | 普通按键 + 修饰键可用 |
| 授权弹窗 + 常驻提示 + 一键中断 | 安全闭环 |
| 局域网实测 | 两台 PC 同网段，延迟 ≤ 60ms |

### P1：可用（+1 周）

- 中继路径适配（跨网络）
- 断线自动重连
- 画质档位切换
- 多显示器选择

### P2：好用（+1-2 周）

- 剪贴板双向同步
- 文件拖拽传输
- 快捷键映射
- 会话录制

---

## 八、验证方式

### 单元测试（新增）

| 测试 | 文件 | 验证 |
| :--- | :--- | :--- |
| 窗口坐标 → 相对位移 | `pc_viewer.rs` | 鼠标移动映射正确 |
| 授权门 | 已有 `mirror.rs` 测试 | 未授权拒绝、授权放行 |
| 中继降级 | 已有 | relay 路径 2Mbps/30fps |

### 集成测试

**文件**：`core/nectarlink-actions/tests/it/two_nodes.rs`

两个节点，一个请求看另一个屏幕。验证：授权前拒绝、授权后收到视频帧、输入事件被接收。

**注意**：这条链路 core 已通，理论上现有测试框架能直接覆盖。

### 手工验证（必须真人做）

| 场景 | 步骤 | 期望 |
| :--- | :--- | :--- |
| 局域网远控 | 两台 PC 同 Wi-Fi，A 控 B | 画面流畅，鼠标跟手 |
| 授权拒绝 | B 点拒绝 | A 收到明确提示，不建立会话 |
| 一键中断 | 会话中 B 按中断 | 会话立即结束，A 看到断开 |
| 中继远控 | B 开移动数据，A 控 B | 可用，延迟 ≤ 300ms |
| 中继 + 存储 | 中继下尝试浏览 B 的文件 | 被拦截（除非开 `remote_files`） |
| UAC 场景 | B 弹 UAC，A 尝试点 | 点不到（已知限制） |

---

## 九、不做的事（明确边界）

| 不做 | 原因 |
| :--- | :--- |
| 新增协议消息 | `MirrorStart`/`OP_VIDEO`/`RemoteInput` 全够用 |
| 改 core 授权逻辑 | `pc_mirror_allowed()` + `PcMirrorRequested` 已完整 |
| 改 TLS/加密 | X25519MLKEM768 + Ed25519 已是最佳 |
| 改中继实现 | `RelayMode::Custom` 只转发密文 |
| 改 `away_mode` 默认值 | 要求 4 明确保持 false |
| 新增文件访问路径 | 远控只传屏幕和输入 |
| 绕过 UAC | 技术上做不到 |
| 改 Android 端 | PC↔PC 不经过手机 |
