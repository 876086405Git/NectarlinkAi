<div align="center">

<img src="assets/brand/icon-256.png" alt="" width="96" height="96">

# Weavela

**一台安卓手机，一台电脑，连成一个整体。**

通知、短信、通话、剪贴板、文件、照片、投屏、把手机应用开在电脑窗口里 —— 安卓与
Windows 之间，也能连 Linux 和 Mac（预览）。免费、开源、本地直连、端到端加密，
不要账号，不经过云。

[![Apps: GPL-3.0-or-later](https://img.shields.io/badge/apps-GPL--3.0--or--later-blue)](LICENSE)
[![Core: MPL-2.0](https://img.shields.io/badge/core-MPL--2.0-blue)](LICENSE)

</div>

## 这个仓库是什么

Weavela 源自 [nectarlink](https://github.com/thtbee/nectarlink)（作者 Bee）。这里是
它的一条**二次开发分支**：有自己的一套改动、自己的名字和图标，不等于上游项目。

当前版本 **0.5.0**（Android versionCode 500999），在 **Windows 11** 上构建与验证：
Qt 6.12 + Rust 1.100 + Android SDK 37 / NDK 30。

### 与上游的差别

**① 手机端的语音听写整块删掉了。**

上游有一个 Dictate 听写条，带离线语音模型。实测在 HyperOS 上跑不起来：ROM 要么没有
系统识别器，要么有但启动不了，自带模型同样吐不出字 —— 功能留着只会误导人。删掉之后：

- 键盘标签页仍有真正的输入框，手机自带键盘（含麦克风键）照样能把字打进电脑；
- Android 安装包从 **129 MB 降到 69.5 MB**；
- 没有任何实际能力损失。

**② 自己的名称、图标与版本线**，遵循上游许可（见 [TRADEMARKS.md](TRADEMARKS.md)：
修改版必须用自己的名称与标记）。Android 包名为 `app.nectarlink.dev`，可与正式版并存安装。

**③ 本分支不提供自动更新。**

更新检查仍指向上游的发布源（`thtbee/nectarlink` 的 channels 分支与 releases），而本仓库
没有发布任何 Release，所以检查结果永远是「已是最新」。想用新版本请从源码构建（见下文）。
这也是「唯一会访问互联网的地方」—— 只向 GitHub 查更新，且可以关掉。

上游项目、它的发行版和文档仍在 [thtbee/nectarlink](https://github.com/thtbee/nectarlink)。
关于上游行为的问题请提到那边；本仓库的改动提到这里。

## 能做什么

完整清单见 [用户指南](docs/guide/README.md)。先是两台电脑之间，再按「你人在哪儿」分几组：

### 两台电脑之间

两台电脑也能配对，全程不需要手机。

**传文件**：双向传，也能整个文件夹发过去；对方离线时排队等着，回来就发。
资源管理器右键的「发送到」里，两台电脑和手机一起列着。

**剪贴板与链接**：一侧复制、另一侧粘贴；链接、地图、地址也能在对面的浏览器里打开。

**找电脑**：让对方响一声，好找到它。

**一套鼠标键盘跨屏幕**：Windows 上鼠标滑出屏幕边缘，就进到旁边那台 Windows 或 Linux 电脑，
键盘跟着过去。不需要 KVM 切换器，也不用再插一套键鼠。

这一组不用手机。发起跨屏操作只有 Windows 能做，接收端 Windows 和 Linux 都行，
Mac 还接不了别的电脑的鼠标键盘。

### 人坐在电脑前，想管手机

- **通知**：手机通知直接出现在电脑上，可回复、可点动作按钮、支持进度类实时更新，
  验证码有「复制」按钮。任一侧清掉，另一侧同步清掉。
- **消息**：短信/彩信，加上 RCS、WhatsApp、Telegram、Signal 等应用的聊天，收进一个收件箱。
- **通话**：来电显示、接听、拒接、挂断都在电脑上；用手机拨号或拨联系人；通话记录可查。
- **文件与文件夹**：双向传，Wi-Fi 速度，断线可续传；资源管理器里有「发送到」，
  手机存储也能在资源管理器里直接浏览；对 LocalSend 设备无需配对即可互传。
- **照片**：手机相册、截图、相册集在电脑上看；「照片备份」按年月把新照片拷到电脑，
  从不删除任何东西。
- **剪贴板**：一侧复制、另一侧粘贴，可选加密历史。密码管理器复制的内容默认不传，
  一次性验证码不进历史。
- **接力**：链接、地图、视频（连播放进度）在另一台设备上打开。

### 人拿着手机，想用电脑

- **触控板、空中鼠标、键盘、演示遥控**；另有一个输入框，用手机自带键盘把字打进电脑。
- **电脑屏幕投到手机**，并能从手机操作。
- **Deck**：类 Stream Deck 的按钮网格，放媒体键、快捷键、应用、OBS、命令，带实时音量与静音。
- **锁屏、睡眠、唤醒**电脑。

### 把手机当外设

- **手机当摄像头**：Zoom、Teams、Meet、OBS、系统相机都能选它。
- **接力相机**：用手机拍一张或扫一份文档，直接进电脑剪贴板。
- **手机当音箱**放电脑的声音；**手机当麦克风**给 Discord / Zoom / OBS / Teams 用
  （需要 VB-CABLE 这类虚拟声卡）。
- **录音笔**：录完直接存到电脑。
- **手机声音上电脑**，不需要开投屏窗口。

### 还有

双向媒体控制、电量提醒、查找设备、可搜索的**时间线**（所有流转记录）、
**命令面板**（`Ctrl+Alt+Space`）、侧边**置物架**、主屏小部件，以及一个专门排查
「为什么连不上」的**连接医生**。可选的 **Nectar Island** 在屏幕顶部显示通话、音乐、传输。
五套主题 **Hive / Bloom / Glass / Graphite / Fluent**，各有明暗两版。
界面语言：英语、德语、土耳其语、简体中文、巴西葡萄牙语、越南语、西班牙语、俄语、
日语、波兰语、乌克兰语、印尼语。

### 各平台支持情况

| 能力 | Windows | Linux | macOS（预览） |
|---|---|---|---|
| 配对与双向 TLS | 是 | 是 | 是 |
| 文件/文件夹传输 | 是 | 是 | 是 |
| 相册浏览与下载 | 是 | 是 | 是 |
| 接力相机 | 是 | 是 | 是 |
| 通话与短信查看 | 是 | 是 | 是 |
| 手机快捷开关与音量 | 是 | 是 | 是 |
| 剪贴板文本/图片同步 | 是 | 是 | 是（文本双向，图片单向入） |
| 系统通知 | 是 | 是 | 是（系统横幅） |
| 手机投屏 | 是 | 是 | 是（H.264） |
| 录屏（MP4） | 是 | 是 | 是（H.264） |
| 电脑声音转发 / 手机当麦 | 是 | 是 | 是（电脑声音需「屏幕录制」权限） |
| 手机当摄像头 | 是 | 是（需 v4l2loopback） | 暂不支持（需 Developer ID 签名构建） |
| 文件管理器里看手机存储 | 是 | 是 | 是（Finder 走 WebDAV） |
| 跨电脑鼠标键盘（屏幕边缘） | 是（发起与接收） | 是（接收） | 否 |

## 隐私与安全

- **本地优先。** 两台设备在你的局域网、USB 线或 Tailscale 上直连，不经过服务器，不要账号。
- **端到端加密。** 连接走 QUIC + TLS 1.3，用配对时交换的设备密钥认证。密钥由 Windows
  DPAPI、macOS 钥匙串、Android Keystore 保护；Linux 目前只靠文件权限。
- **共享什么由你定。** 每台已配对设备各有独立的能力开关。远程控制电脑、执行 shell 命令、
  访问手机存储，默认全关，你不打开就不通。
- **只有这些会联网**：向 GitHub 查更新（可关）、匿名的每日计数（只报版本、平台、机型，
  无 ID，可关）、你主动发送的问题报告；以及如果你打开了「用移动数据连接」，那条链路上的
  中继（它看不到内容）。

细节见 [隐私与安全](docs/guide/privacy-and-security.md) 与
[安全模型](docs/technical/security-model.md)。

## 架构

```
  Android 应用 (Kotlin, Compose)        桌面应用 (Qt Quick, Rust)
            |                                      |
         UniFFI                                 cxx-qt
            |                                      |
            v                                      v
  +------------------------+  QUIC (iroh),  +------------------------+
  | nectarlink-core        |<-------------->| nectarlink-core        |
  | 配对、会话、存储、能力  |  端到端加密    | 配对、会话、存储、能力  |
  +------------------------+                +------------------------+
```

- **一套内核，两个前端。** 协议、配对、会话、信任库、能力矩阵都在 Rust（`core/`）里，
  两端跑同一份代码。
- **两边都是原生的。** 桌面端 Qt Quick + Rust（Windows / Linux / macOS），
  安卓端 Jetpack Compose（API 26+）。
- **能力矩阵。** 两端各自算出这对设备支持什么、缺什么要怎么开，所以界面不会给你一个
  按了没反应的按钮。
- **协议。** 有版本、有文档：[docs/protocol/v0.md](docs/protocol/v0.md)。QUIC 流上跑
  带长度前缀的 CBOR 消息。

## 仓库结构

```
core/
  nectarlink-protocol/   消息类型、分帧、配对密码学              (MPL-2.0)
  nectarlink-core/       身份、信任库、配对、会话、能力          (MPL-2.0)
  nectarlink-ffi/        给安卓用的 UniFFI 绑定                 (MPL-2.0)
  nectarlink-adb/        走 USB 时用的 PC 端 adb 客户端          (MPL-2.0)
  nectarlink-actions/    agent 动作注册表与网关                 (MPL-2.0)
  nectarlink-mcp/        给 AI agent 用的 MCP 服务与 CLI        (GPL)
  nectarlink-cli/        命令行客户端                           (GPL)
  nectarlink-feed-signature/  更新源的签名与校验                (GPL)
desktop/
  app/                   桌面应用：Rust 宿主、cxx-qt 桥、QML 界面 (GPL)
  vcam/                  Windows 11 虚拟摄像头（Media Foundation DLL）(GPL)
  credprov/              Windows 凭据提供程序（手机解锁）        (GPL)
  pam-unlock/            Linux-PAM 校验与注册（手机解锁）        (GPL)
  shellmenu/             Windows 资源管理器右键「发送」处理器    (GPL)
  installer/             NSIS 安装脚本与 Sparse Package 清单      (GPL)
  packaging/             Linux 包、macOS DMG 脚本、安装脚本        (GPL)
android/                 安卓应用：Kotlin + Jetpack Compose (API 26+) (GPL)
assets/fonts/            两端随包发布的字体                       (OFL-1.1)
assets/brand/            应用图标（见商标政策）
tools/xtask/             代码生成（主题令牌）与检查                (GPL)
third_party/             打过补丁的依赖，各自原许可
spikes/                  技术试验与结论
scripts/                 构建、打包、检查脚本
docs/                    指南、技术文档、协议、设计系统           (CC BY 4.0)
```

## 从源码构建

| 部分 | 需要什么 |
|---|---|
| 核心与 CLI | [Rust](https://rustup.rs)（stable，版本钉在 `rust-toolchain.toml`） |
| Windows 应用 | Windows 11、VS 2022 Build Tools（C++）、[Qt 6.12](https://www.qt.io/download-open-source) MSVC 2022 x64 |
| Linux 应用 | Ubuntu 24.04 或更新（glibc 2.39）、C++17 编译器、pkg-config、X11/Wayland/D-Bus 开发包、[Qt 6.12](https://www.qt.io/download-open-source)（`gcc_64`，含 Qt Shader Tools 与 Qt Wayland Compositor） |
| macOS 应用 | macOS 14+、Xcode Command Line Tools、[Qt 6.12](https://www.qt.io/download-open-source)（或 Homebrew Qt 6） |
| 安卓应用 | Android SDK（platform 37、NDK 30.0.16248370）、JDK 17+、`cargo-ndk`（见 [android/README.md](android/README.md)） |

Linux 上要硬件编解码，另装 `libavcodec-dev` 和 `libavutil-dev`。

```bash
git clone https://github.com/876086405Git/Weavela.git
cd Weavela

cargo build -p nectarlink-desktop          # 桌面端（需 Qt bin 在 PATH，或设 QMAKE）
cargo test --workspace                     # 全部 Rust 测试

cd android && ./gradlew assembleGithubRelease   # 安卓 APK
```

Windows 上出安装包：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/package.ps1
# 产物：target\package\Weavela-<版本>-x64-setup.exe
```

全量自检（加 `-Android -Arm64` 会连安卓与 arm64 一起查）：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/check.ps1
```

### 构建 macOS 应用

```bash
./desktop/packaging/macos/build-dmg.sh
```

需要 Qt 6.12；脚本会自己找 Homebrew 装的 Qt。产出的 DMG 是未签名版本，首次打开要
右键「打开」。

### 用 Nix

```bash
nix develop      # 开发环境
nix build        # 构建
```

## 文档

- [用户指南](docs/guide/README.md) —— **注意：这份指南描述的是上游功能。凡提到语音听写
  的地方，本分支已经没有该功能。**
- [更新日志](CHANGELOG.md) —— 每个版本改了什么。
- [协议](docs/protocol/v0.md)、[安全模型](docs/technical/security-model.md)、
  [设计系统](docs/design/README.md)。
- [参与贡献](CONTRIBUTING.md)、[翻译](docs/translating.md)。

## 问题与想法

提到[本仓库的 issues](https://github.com/876086405Git/Weavela/issues)。提之前先搜一下，
可能已经有人问过。

## 参与贡献

欢迎。开工前请读 [CONTRIBUTING.md](CONTRIBUTING.md)：提交信息、代码风格、测试要求都在里面。

## 许可

- 应用（桌面端、安卓端、CLI、MCP）：**GPL-3.0-or-later**
- 核心（`core/`）：**MPL-2.0**
- 文档：**CC BY 4.0**
- 字体：**OFL-1.1**

名称与图标另有[商标政策](TRADEMARKS.md)：修改版必须换成自己的名称与图标。
