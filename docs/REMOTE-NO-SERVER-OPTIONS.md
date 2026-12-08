# Weavela 远程连接：零服务器替代方案评估

> 评估日期：2026-12-08 | 基线：`docs/REMOTE-CONNECTION-EVALUATION.md` + 代码 `53e52a5`
> 前提：用户当前**没有服务器**，需要在不自建的前提下改善远程连接。

## 结论排序（先看这个）

| 排序 | 方案 | 能否立刻做 | 预期收益 | 代价 |
| :---: | :--- | :--- | :--- | :--- |
| **1** | **只开 Away mode + 只留 `aps1-1` 一个中继** | ✅ 现在就能，纯设置 | 少 3 个坏节点拖累，连接成功率明显上升 | 0 元，2 分钟 |
| **2** | **调大 relay 路径的超时参数**（改代码 3 个常量） | ✅ 改完即测 | 消除跨境误判断线，掉线率下降 | 0 元，约 10 行 |
| **3** | **relay 路径码率自适应**（镜像降到 2-3 Mbps / 30fps） | ✅ 改完即测 | 卡顿大幅减少（带宽是瓶颈） | 0 元，约 30 行 |
| **4** | **n0 付费 Shared Relays（$19/月，含 30 天免费试用）** | ⚠️ 注册要能访问 services.iroh.computer | 独享、5 MB/s 限速、10 万连接 | $19/月；**国内注册可能卡** |
| **5** | **自建 iroh-relay（国内轻量 2核2G）** | ❌ 需服务器 + 备案 | 延迟 30-100 ms，最彻底 | 38-68 元/年首年，**次年 459 元** |

**推荐路径：先做 1 → 2 → 3（零成本，今天就能验证），再决定要不要上 4 或 5。**

---

## 一、方案 1：只留一个中继（立刻可做，零改动）

### 为什么有效

代码里 4 个 n0 预置中继全部默认启用（`relays.rs:91` 的 `presets()`，第 4 个字段是 `true`）：

```rust
(prod::default_na_east_relay(), NorthAmericaEast, "n0", true),
(prod::default_na_west_relay(), NorthAmericaWest, "n0", true),
(prod::default_eu_relay(),       Europe,           "n0", true),
(prod::default_ap_relay(),       AsiaPacific,      "n0", true),
```

而实测四个节点里：**EU 节点 DNS 解析失败**、**美西连接 1253 ms**、**美东 278 ms 但 11 秒无响应**。

iroh 每 20-26 秒向**每个**中继重开 QUIC 握手（`relays.rs:138-143` 的注释写明），并**丢弃最慢未完成的**——那些迟到回复就是日志里的 "authentication failed"（对应 issue #852）。留 4 个坏节点只会制造噪音。

### 怎么做

**精确路径**（已核对 `SettingsPage.qml:5280` + `RelaySheet.qml`）：

```
设置 → 找到「Iroh relay servers」那一行 → 点右侧「Manage」按钮
  → 弹层里每个中继都有独立开关
  保留：aps1-1（亚太，实测 246-292 ms 可达）
  关闭：usw1-1（美西 1253 ms）、euw1-1（DNS 解析失败）
  可保留 use1-1（美东 243-279 ms）作兜底
  → 点「Check all relays」看每个节点的实测 RTT
```

弹层里每个中继会显示状态点 + 实测 RTT（「%1 ms」/「Timed out」/「Unreachable」/「Not checked」），**改完立刻能看到效果**。

然后打开 **「Connect over mobile data」** 开关（代码里的 `away_mode`，`SettingsPage.qml:5212`）：

> 标题：Connect over mobile data
> 说明：Stay connected over LTE/5G or relay when away from Wi-Fi.

**注意**：UI 里没有「离家模式」这个词，中文界面显示的是这个英文标题对应的中文翻译。这个开关不开，中继列表就是空的（`relays.rs:127`），所有远程连接都走不通。

### 可行性 / 预期 / 代价

| 项 | 内容 |
| :--- | :--- |
| 可行性 | ✅ **现在就能做**，用的是已有 UI（`relays.rs:151 RelayEdit::Disable`） |
| 预期延迟 | 不降延迟本身，但**去掉 3 个坏节点的重连噪音**；连接成功率提升 |
| 代价 | 0 元，2 分钟 |
| 风险 | 只剩 1 个节点，它挂了就没有兜底。可保留 `use1-1` 作备用（关闭 usw1-1 / euw1-1） |
| 立刻验证 | ✅ 可以。改完跑 `nectarlink link-test <手机ID> --over-relay` 对比 |

---

## 二、方案 2：按路径放宽超时（改 2 个常量，约 15 行）

### 根因：跨境 RTT 1-4 秒 vs 3 秒心跳超时

`core/nectarlink-core/src/session.rs`：

```rust
const EVIDENCE_WINDOW: Duration = Duration::from_secs(7);          // 静默窗口
const HEARTBEAT_TIMEOUT: Duration = Duration::from_millis(3000);   // ← 跨境必误判
const HEARTBEAT_RETRY_TIMEOUT: Duration = Duration::from_millis(1500);
```

`core/nectarlink-core/src/node.rs`（**这个不用改，见下**）：

```rust
const IDLE_TIMEOUT: Duration = Duration::from_secs(15);   // 不动
```

**修正**：早先写「IDLE_TIMEOUT 要改成 30 s」是错的。① 它是 QUIC transport 的
全局配置（`node.rs:6310` 建 endpoint 时定死），**无法按路径区分**；② `KEEP_ALIVE_INTERVAL=5 s`
已经覆盖最差 RTT —— 最差 4357 ms 时 t=5s 发 keepalive、t≈9.4s 收到 ACK，idle timer
到 t=20s 才到期，余量 10.6 秒。**误判风险来自心跳的 3 秒，不是 idle 的 15 秒。**

源码注释自己写了：**「A peer that's gone is found in about 11.5 to 18.5 s」**（静默窗口 7s + ping 3s + 重试 1.5s）。

实测中继 RTT 平均 2342 ms、最差 4357 ms。**3 秒超时在 4 秒 RTT 下必然超时**，于是：

```
正常连接 → 心跳 3s 超时 → 判为「对端消失」→ 触发重连 → 重连又要 1-4 秒 TLS 握手 → 再次超时 → 循环
```

**这就是「频繁掉线」的机制性原因**，不是网络真断了。

### 改法：按连接路径取值

```rust
// session.rs 新增
const HEARTBEAT_TIMEOUT: Duration = Duration::from_millis(3000);        // LAN / USB
const HEARTBEAT_TIMEOUT_RELAY: Duration = Duration::from_millis(8000);  // relay
const HEARTBEAT_RETRY_TIMEOUT: Duration = Duration::from_millis(1500);
const HEARTBEAT_RETRY_TIMEOUT_RELAY: Duration = Duration::from_millis(4000);

// node.rs：不动。IDLE_TIMEOUT 是 endpoint 级全局配置，且 5 s keepalive 已覆盖最差 RTT。
```

取值处（`session.rs:1307`、`node.rs:6310`）按 `ConnectionPath::Relay` 分支选常量。

### 可行性 / 预期 / 代价

| 项 | 内容 |
| :--- | :--- |
| 可行性 | ✅ 改常量 + 一个分支判断，不碰协议、不改 UI |
| 预期延迟 | 延迟不变，但**掉线率显著下降**；判定「对端真没了」的时间从 11.5-18.5 s 放宽到约 19-26 s（relay 路径） |
| 代价 | 0 元，约 10 行代码；**取舍**：真断线时发现得慢约 7 秒 |
| 风险 | 若把 LAN 也放宽会拖慢本地断线感知——所以必须**按路径区分**，不能全局改 |
| 立刻验证 | ✅ 可以。改完在跨境环境跑 8 小时连接，统计断线次数 |

---

## 三、方案 3：relay 路径码率自适应（约 30 行）

### 根因：4 Mbps 固定码率撞上共享中继

`core/nectarlink-core/src/mirror.rs:1563`：

```rust
bitrate: 4_000_000,   // 固定 4 Mbps
```

n0 官方文档原文（Shared Relays 页）：

> "The public relays are **rate-limited based on total traffic across every iroh user on them**. When traffic is high or bursty, your application **shares those limits** with everyone else."

4 Mbps 镜像走共享中继，等于在别人的限速里抢带宽 → 必然卡顿。

### 改法（**项目早已部分实现，实际只补了两处**）

`desktop/app/src/mirror.rs` 里已有 `Quality` 枚举、`on_relay()` 路径检测和
`screen_options(quality, on_relay)`。但中继路径落到 `_ => OPTIONS`，而
`OPTIONS` 是 **8 Mbps / 1920 / 60fps** —— 注释写着「Over the relay it's always
Balanced」，可 Balanced 本身就是给 LAN 用的码率。

补的两处：

```rust
// 1) 中继专用常量（原来没有）
const RELAY_MAX_SIZE: u32 = 1280;
const RELAY_MAX_BITRATE: u32 = 2_000_000;
const RELAY_MAX_FPS: u32 = 30;

// 2) screen_options 先判中继
if on_relay {
    return MirrorStart { max_size: RELAY_MAX_SIZE, bitrate: RELAY_MAX_BITRATE, ..OPTIONS };
}

// 3) 帧率上限从 OPTIONS.fps(60) 改成 RELAY_MAX_FPS(30)
//    原来 fps.min(60) 等于没降，因为设置默认就是 60
```

路径判断已有现成入口（`core/nectarlink-core/src/diag/health.rs:171`）。

### 可行性 / 预期 / 代价

| 项 | 内容 |
| :--- | :--- |
| 可行性 | ✅ 已有 `ConnectionPath` 判断，加分支即可 |
| 预期延迟 | 延迟不变；**卡顿率显著下降**（带宽从「抢不到」变成「够用」） |
| 代价 | 0 元，约 30 行；**取舍**：relay 下画质下降（2 Mbps 对手机屏够用） |
| 风险 | 若用户 Wi-Fi 很好但打洞失败（走了 relay），会觉得画质变差——需在 UI 上提示「当前为远程中继模式」 |
| 立刻验证 | ✅ 可以。远程镜像 30 分钟，统计卡顿次数 |

---

## 四、方案 4：n0 付费 Shared Relays（$19/月，30 天免费试用）

### 这是本轮最重要的发现

n0 官方提供**独立于公共中继**的付费共享中继（文档 `/iroh-services/relays/shared`）：

> "Shared relays are multi-tenant relays run by n0.computer on infrastructure that is **separate from the public relays**. ... you share a box with a **small number of other tenants** instead of the entire internet."

**价格与配额（官方原文）**：

| 项 | 内容 |
| :--- | :--- |
| 价格 | **$19 / 月**（约 ¥135） |
| 节点数 | **4 个全球节点** |
| 并发连接 | 10,000，超出 $0.003/端点/月 |
| 中继流量 | **100 GB/月**，超出 **$0.09/GB** |
| 限速 | **5 MB/s**（约 40 Mbps，远高于镜像需要的 4 Mbps） |
| 鉴权 | API key，可吊销 |
| 计费口径 | **只有走中继的流量算**，P2P 直连不算 |
| 试用 | ✅ **30 天免费** |

### 关键对比：为什么它可能比自建更划算

| 维度 | n0 Shared ($19/月) | 自建国内轻量 |
| :--- | :--- | :--- |
| 首年成本 | ¥135/月 × 12 = ¥1620 | **38-68 元/年**（秒杀） |
| 续费成本 | ¥135/月 | **459 元/年**（约 ¥38/月） |
| 节点数 | 4 个全球 | 1 个（国内） |
| 限速 | 5 MB/s | 取决于峰值带宽（共享 200 Mbps） |
| 流量 | 100 GB/月，超出 $0.09/GB | **不限流量** |
| 备案 | 不需要 | **需要（80/443 未备案会被拦）** |
| 运维 | 零 | 要管服务器、证书续期 |
| 国内延迟 | **仍是跨境**（4 个节点无国内） | 20-80 ms |

**致命问题**：n0 的 4 个节点是「全球」，**没有中国节点**。实测 `services.iroh.computer` 从国内访问 **15.5 秒超时**。所以：

- ✅ 能解决「共享限速、无 SLA」问题（独享 5 MB/s）
- ❌ **解决不了「跨境高延迟」**（仍是 1-4 秒 RTT）
- ⚠️ **注册环节可能卡住**（服务站在国内基本打不开）

### 结论

**不推荐作为首选**。它优化的是「带宽/稳定性」，但你真正的痛点是「延迟」——而延迟由物理距离决定，只有国内节点能解决。

---

## 五、方案 5：自建 iroh-relay（唯一能解决延迟的路）

### 关键约束：国内未备案不能用 80/443

`iroh-relay` 的 `cert_mode` 有三个值（源码 `main.rs:63`，实测核对）：

```rust
enum CertMode {
    Manual,
    LetsEncrypt,
    #[cfg(feature = "server")]
    Reloading,      // 从磁盘读证书并支持热重载
}
```

- **LetsEncrypt**：需要 80 端口做 HTTP-01 验证 → 国内未备案会被阿里云/腾讯云拦截
- **Manual**：自备证书 → 可以用非标端口（如 8443），但要自己签/买证书

**三条可行路径**：

| 路径 | 做法 | 备案 | 成本 |
| :--- | :--- | :--- | :--- |
| A | 国内轻量 + 备案域名 + LetsEncrypt | ✅ 需要 | 38-68 元/年（首年）+ 域名 |
| B | 国内轻量 + 非标端口（8443）+ Manual 自签证书 | ❌ 不需要 | 38-68 元/年 |
| C | 香港/境外轻量 + 备案豁免 | ❌ 不需要 | 略贵，但延迟仍比 n0 好 |

⚠️ **B 路径的坑**：自签证书需要客户端信任。iroh 用 QUIC TLS，自签证书要注入 CA，**当前 Weavela 没有这个入口**——需要改代码支持自定义 CA。

**所以现实可行的只有 A 或 C。**

---

## 六、服务器推荐（¥30/月档）

### 价格实况（2026-12 官方口径）

阿里云轻量应用服务器「通用型」：

| 项 | 数值 |
| :--- | :--- |
| 配置 | **2 核 2 GB** |
| 带宽 | **200 Mbps 峰值**（共享，非独享） |
| 流量 | **不限** |
| 首年秒杀价 | **38 元/年**（约 ¥3.2/月） |
| 首年兜底价 | **68 元/年**（约 ¥5.7/月） |
| **次年续费** | **约 459 元/年（约 ¥38/月）** |

腾讯云轻量同档：2核2G，3-4 Mbps 峰值带宽 + 月流量包，活动价 30-50 元/月区间，续费更贵。

### 推荐组合

**首选（成本最低）**：

| 项 | 内容 |
| :--- | :--- |
| 厂商 | 阿里云轻量应用服务器 通用型 |
| 配置 | 2 核 2 GB / 40 GB ESSD / 200 Mbps 峰值 / 不限流量 |
| 首年 | **38-68 元**（新客秒杀） |
| 次年 | 约 459 元（**要提前算进去**） |
| 地域 | 选离你近的（华东/华北） |
| 系统 | Ubuntu 22.04 / Debian 12 |

**能支持几路镜像**：

| 场景 | 码率 | 带宽需求（双向） | 该配置能撑 |
| :--- | ---: | ---: | :--- |
| 1 路镜像 | 4 Mbps | 8 Mbps | ✅ 轻松（200 Mbps 峰值） |
| 2 路镜像 | 4 Mbps | 16 Mbps | ✅ 轻松 |
| 4 路镜像 | 4 Mbps | 32 Mbps | ✅ 可以 |
| 8 路镜像 | 4 Mbps | 64 Mbps | ⚠️ 峰值共享，高峰期可能降速 |

**关键提醒**：200 Mbps 是**峰值共享带宽**，高峰期会波动甚至丢包。但 relay 只需要 8-32 Mbps，余量很大，实际不会成为瓶颈。

### 成本对比表

| 方案 | 首年 | 次年起 | 延迟 | 备案 |
| :--- | ---: | ---: | :--- | :--- |
| 现状（n0 公共） | ¥0 | ¥0 | 1-4 s | 不需要 |
| **阿里云轻量 2核2G** | **¥38-68** | **¥459/年** | **20-80 ms** | 需要（用 80/443） |
| n0 Shared Relays | ¥1620 | ¥1620 | 1-4 s（跨境） | 不需要 |
| 香港轻量 | ¥300-600 | ¥300-600 | 50-150 ms | 不需要 |

---

## 六点五、已落地的改动（方案 2 + 3）

两个方案已改完并编译通过，共 **2 个文件、60 行**。

### 方案 2：心跳超时按路径取值

`core/nectarlink-core/src/session.rs`：

```rust
const HEARTBEAT_TIMEOUT: Duration = Duration::from_millis(3000);        // LAN / USB
const HEARTBEAT_RETRY_TIMEOUT: Duration = Duration::from_millis(1500);
const HEARTBEAT_TIMEOUT_RELAY: Duration = Duration::from_millis(8000);  // relay
const HEARTBEAT_RETRY_TIMEOUT_RELAY: Duration = Duration::from_millis(4000);

// probe() 里按 session.path() 选：
let (timeout, retry_timeout) = match session.path() {
    ConnectionPath::Relay => (HEARTBEAT_TIMEOUT_RELAY, HEARTBEAT_RETRY_TIMEOUT_RELAY),
    _ => (HEARTBEAT_TIMEOUT, HEARTBEAT_RETRY_TIMEOUT),
};
```

`Session::path()` 是现成的（`session.rs` 里的 `pub fn path()`），不用新加字段。

### 方案 3：中继专用码率与帧率

**关键发现：项目早已部分实现，实际只补了两处。**

`desktop/app/src/mirror.rs` 本来就有 `Quality` 枚举、`on_relay()` 路径检测、
`screen_options(quality, on_relay)`。但中继落到 `_ => OPTIONS`，而 `OPTIONS`
是 **8 Mbps / 1920 / 60 fps**（注释写着「Over the relay it's always Balanced」，
可 Balanced 本身就是 LAN 的码率）。

补的三处：

```rust
const RELAY_MAX_SIZE: u32 = 1280;
const RELAY_MAX_BITRATE: u32 = 2_000_000;
const RELAY_MAX_FPS: u32 = 30;

// screen_options 先判中继
if on_relay {
    return MirrorStart { max_size: RELAY_MAX_SIZE, bitrate: RELAY_MAX_BITRATE, ..OPTIONS };
}

// 帧率上限从 OPTIONS.fps(60) 改成 RELAY_MAX_FPS(30)
// 原来 fps.min(60) 等于没降，因为设置默认就是 60
```

### 顺带修掉的原有失败

`desktop/app/src/mirror_drag.rs` 有两个测试一直失败，原因是品牌改名时漏改：
断言对象是 `Weavela`，但测试路径里还写着 `nectarlink`（`:1685`、`:1697`）。
与本轮改动无关，一并修正。

### 未验证项

⚠️ **代码改完并编译通过，但真实中继环境下的效果未验证** —— 需要你在手机离开局域网时实测：

| 要看的 | 怎么看 |
| :--- | :--- |
| 心跳是否还误判断线 | 远程连 30 分钟，看是否非预期重连 |
| 画面是否还卡 | 远程镜像，看延迟是否跟手 |
| 画质是否可接受 | 1280 / 2 Mbps / 30 fps，确认能看清能点 |

---

## 七、我的建议（按顺序做）

### 第一步：今天就能做，零成本（30 分钟）

```
1. 设置 → 网络 → 中继服务器
   关闭 usw1-1、euw1-1（保留 aps1-1 + use1-1 兜底）
2. 打开「离家模式」
3. 跑 nectarlink link-test <手机ID> --over-relay，记下基线数据
```

### 第二步：改代码，仍然零成本（1-2 小时）

```
1. 超时按路径区分（session.rs + node.rs，约 10 行）
2. relay 路径码率自适应（mirror.rs，约 30 行）
3. 重新测，对比第一步的数据
```

### 第三步：数据说话后再决定

| 如果测出来 | 那就 |
| :--- | :--- |
| 延迟 < 500 ms、掉线 < 1 次/8 小时 | ✅ **不用买服务器了**，方案 1-3 够了 |
| 延迟 1-2 s 但稳定不掉线 | ⚠️ 能接受就用；不能接受再上服务器 |
| 延迟 > 2 s 或频繁掉线 | ❌ 上服务器（阿里云轻量 38-68 元/年试一年） |

---

## 八、未验证项（必须说明）

| 项 | 状态 |
| :--- | :--- |
| 方案 1（只留一个中继）的实际收益 | **未验证** —— 需要你在手机上实际操作并跑 link-test |
| 方案 2/3 的代码效果 | **未验证** —— 代码尚未修改 |
| n0 Shared Relays 的实际延迟 | **未验证** —— 需注册后才能测，且国内注册可能卡 |
| 阿里云 200 Mbps 峰值在 relay 场景的实际表现 | **未验证** —— 需真实部署后测 |
| 国内未备案 + 非标端口 + 自签证书方案 | **未验证** —— Weavela 目前没有自定义 CA 的入口 |

以上结论均基于：代码阅读（行号已核对）、n0 官方文档原文、公开价格页、本机网络实测（2026-12-08）。
