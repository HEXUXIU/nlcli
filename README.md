<div align="center">

# nl — NodeLoc 终端客户端

**一个二进制，两种用法：给人用的 TUI · 给 AI / 脚本用的 CLI + MCP**

![version](https://img.shields.io/badge/version-0.2.0-blue)
![Go](https://img.shields.io/badge/Go-1.26-00ADD8?logo=go&logoColor=white)
![platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows%20%7C%20Android-lightgrey)
![status](https://img.shields.io/badge/NodeLoc-非官方-orange)

> **非官方粉丝作品，与 NodeLoc 官方无关。**
> 数据来自 nodeloc.com 网页与官方开源 App 使用的 `/api/v1` JSON 接口（NodeLoc 3.0 Alpha，官方 API 文档尚未公布），接口随时可能变化。启动画面、`?` 帮助和 `^K` 里都写着这句话。

<p align="center">
  <img src="shots/01-home.png" alt="nl 首页：浮岛 · 脉络" width="860">
</p>

<p align="center"><sub>「浮岛 · 脉络」—— 浮在画布上的卡片 + 左侧一条按节点着色的时间线，每个主题一颗珠子</sub></p>

[快速开始](#快速开始) · [截图](#截图) · [按键](#tui-按键) · [登录](#登录可选) · [CLI / MCP](#ai--脚本模式) · [性能](#性能) · [测试情况](#测试情况)

</div>

---

## 它是什么

| | |
|---|---|
| 🖥️ **给人用的 TUI** | 「浮岛 · 脉络」设计：卡片悬浮 + 左侧时间线（节点颜色取自 `/api/v1/nodes` 的 `color`），楼中楼阅读器，`^K` 万能跳转，手机竖屏（Termux）布局，深浅两套主题，弹簧动效 |
| 🤖 **给 AI / 脚本用的子命令** | `nl feed / topic / search …`，加 `--json` 输出稳定 JSON；`nl schema` 打印机器可读的命令说明；`nl mcp` 作为 stdio MCP server 提供同一套工具 |

## v0.2 新内容

- 🎨 **全新界面**（按定稿设计 `design/` 实现）：卡片悬浮 + 左侧时间线；节点颜色取自 `/api/v1/nodes` 的 `color`（父节点兜底、饱和度上限约 0.5、太暗的转灰绿）；用户名颜色取自头像主色（k-means），亮度自动调到与底色对比度 ≥ 4.5:1，结果缓存在本机
- 📇 **信息更全**：置顶 / 热 / 抽奖 / 新 / 精华标记、标签、`t/id`、发帖时间 + 最后回复时间（聚焦时显示精确 `HH:MM`）、赞同 / 回复 / 浏览、节点帖子数、登录状态、`3 / 30` 位置、缓存 / 同步状态（● 已同步 ◌ 离线 ◐ 同步中 ✕ 出错）、楼主徽章、头衔 / 小徽章、楼层号、`↩ 回复对象`、已读范围、「上次读到这里 · 下面 N 条新回复」
- ✨ **动效**：harmonica 弹簧（参数见 `design/MOTION.md` v2 表），1/8 格的卡片边缘与阴影，选中时时间线绿段伸缩、珠子脉冲与涟漪，打开主题的共享元素过渡，`^K` 渐变压暗，新主题从上方推入，数字只滚动变化的那一位。**只在有动画时才 60fps 刷新，静止时 0 CPU。** `NL_REDUCED_MOTION=1`（或按 `M`、或 Apple Terminal 默认）只保留 120ms 颜色渐变；慢连接自动降到 30 → 15fps → 减弱模式
- 💛 **人性化**：每屏只显示当下有用的 5–7 个按键提示；离线时照常看缓存，横幅倒计时静默重试（2→4→8→16→30 秒）；赞同 / 收藏立即生效、3 秒内 `u` 撤销（撤销不发任何请求）；只有发出、删除这类不可逆操作才确认；首次启动一屏讲完 6 个键并可切换密度（`D`）和动效（`M`）；记住每个主题读到哪一楼
- 🆕 **新功能**：通知改用 JSON 接口 `GET /api/v1/notifications`（含已读 / 未读）；发主题 + 草稿（`$EDITOR` 编辑，确认框里 Tab 补全节点 / 标签）+ 上传附件；收藏列表、浏览历史（本机）、已关注节点信息流、私信——全部在 TUI 里
- ⚡ **性能**：自有 cell 缓冲区 + 逐格差分输出（同步输出模式 2026 包裹每帧），宽度表、卡片排版按宽度缓存、ETag 磁盘缓存（304 不传正文）、长连接、相同请求合并。实测数据见下文「[性能](#性能)」

---

## 快速开始

### 安装

**一行安装（推荐）：**

```bash
curl -fsSL https://raw.githubusercontent.com/HEXUXIU/nlcli/main/install.sh | sh
```

自动识别系统和架构，从 [Releases](https://github.com/HEXUXIU/nlcli/releases) 下载对应二进制，校验 sha256 后装到 `/usr/local/bin`（没权限时装到 `~/.local/bin`）。指定版本 / 目录：

```bash
curl -fsSL https://raw.githubusercontent.com/HEXUXIU/nlcli/main/install.sh | NL_VERSION=v0.2.0 NL_INSTALL_DIR=$HOME/.local/bin sh
```

Windows 没有一行安装，请去 [Releases](https://github.com/HEXUXIU/nlcli/releases) 下载 `nl-windows-amd64.exe`。

**手动安装：**从 [Releases](https://github.com/HEXUXIU/nlcli/releases) 下载对应平台的文件，改名为 `nl` 放进 PATH（每个版本都由 GitHub Actions 自动打包，带 `sha256sums.txt` 校验和）。也可以从 [`bin/`](bin/) 里选：

| 平台 | 文件 |
|---|---|
| Linux x86_64 | `nl-linux-amd64` |
| Linux ARM64（树莓派、ARM 服务器） | `nl-linux-arm64` |
| Android Termux | `nl-android-arm64`（推荐）或 `nl-linux-arm64` |
| macOS Apple 芯片 / Intel | `nl-darwin-arm64` / `nl-darwin-amd64` |
| Windows x64 | `nl-windows-amd64.exe`（请在 Windows Terminal 里用） |

```bash
chmod +x nl-linux-amd64 && sudo mv nl-linux-amd64 /usr/local/bin/nl
nl            # 打开 TUI
```

> **macOS** 首次运行若提示“无法验证开发者”：`xattr -d com.apple.quarantine ./nl-darwin-arm64`。
>
> **Termux**：`mv nl-android-arm64 $PREFIX/bin/nl && chmod +x $PREFIX/bin/nl`；`o` 键用 `termux-open-url` 打开浏览器（需安装 termux-api）。
>
> **从源码构建**（Go 1.26+）：`VERSION=0.2.0 ./build.sh`，产物在 `dist/bin/`。

### 布局随宽度自适应

| 宽度 | 布局 |
|---|---|
| ≥ 165 列 | 三栏：节点栏 + 信息流 + 预览 |
| 110–164 列 | 节点栏 + 信息流 |
| 80–109 列 | 只有信息流 |
| < 80 列 | 手机竖屏布局（约 52 列，适合 Termux） |

阅读器 ≥ 140 列时带右侧「楼层脉络」。

---

## 截图

<p align="center">
  <img src="shots/02-reader.png" alt="阅读器" width="860">
</p>
<p align="center"><sub>阅读器 · 楼中楼</sub></p>

| | |
|---|---|
| ![^K 跳转](shots/03-quick.png) | ![浅色](shots/06-light.png) |
| *`^K` 万能跳转* | *浅色主题* |
| ![手机](shots/04-phone.png) | ![手机浅色](shots/05-phone-light.png) |
| *手机竖屏* | *手机浅色* |

更多截图：[`07-reader-phone`](shots/07-reader-phone.png)（手机阅读器）、[`08-first-run`](shots/08-first-run.png)（首次启动）、[`09-splash`](shots/09-splash.png)（无缓存冷启动）、[`10-offline`](shots/10-offline.png)（离线横幅）、[`11-compose`](shots/11-compose.png)（发主题确认框）、[`12-notifications`](shots/12-notifications.png)（未登录时的通知页）、[`13-help`](shots/13-help.png)。

📹 **真实录屏**：[`shots/demo.mp4`](shots/demo.mp4) —— 选中移动、打开主题、翻页、返回、`^K`。

> 所有截图都是真实 TUI 在固定尺寸的伪终端里运行、用设计稿同一个渲染器转成的 PNG（数据来自本地快照，见 `tools/shots.sh`）。

---

## TUI 按键

状态栏随时显示当前屏幕最常用的几个键，`?` 列出全部。

### 最常用的几个

| 键 | 作用 |
|---|---|
| `j` `k` / `↑` `↓` / 滚轮 | 上下移动（到底自动翻页） |
| `⏎` `l` `→` / 双击 | 打开主题 |
| `Esc` `h` `←` `q` | 返回全部动态 / 退出 |
| `n` / `N` | 下一个 / 上一个未读主题 |
| `Space` `b` | 翻**预览**（不用打开就能读） |
| `^K` | 万能跳转：节点、`t/123` 主题、`@用户`、`>命令`、`/全文搜索` |
| `/` | 全文搜索 |
| `1`–`4` | 最新 / 热门 / 飙升 / 新帖 |
| `T` / `D` / `M` | 明暗主题 / 舒适↔紧凑 / 动效开↔减弱（都会记住） |
| `i` | 通知 |

<details>
<summary>全部按键（点击展开）</summary>

| 键 | 首页 | 阅读器 |
|---|---|---|
| `j` `k` / `↑` `↓` / 滚轮 | 上下移动（到底自动翻页） | 滚动 |
| `⏎` `l` `→` / 双击 | 打开主题 | — |
| `Esc` `h` `←` `q` | 返回全部动态 / 退出 | 返回列表（回到同一张卡片） |
| `n` / `N` | 下一个 / 上一个未读主题 | 下一条新回复；读完后跳到下一个未读主题 |
| `Space` `b` | 翻**预览**（不用打开就能读） | 下一屏 / 上一屏 |
| `J` `K` | — | 下一楼 / 上一楼 |
| `g` | 去节点（模糊搜索，最近去过的在前）；`g g` 回到顶部 | 回到 #1（`G` 最后一楼） |
| `1`–`4` | 最新 / 热门 / 飙升 / 新帖 | 同左 |
| `^K` | 万能跳转：节点、`t/123` 主题、`@用户`、`>命令`、`/全文搜索` | 同左 |
| `/` | 全文搜索 | 同左 |
| `+` / `-` | 赞同首帖 | 赞同 / 反对选中楼层（再按一次取消） |
| `B` | 收藏首帖 | 收藏选中楼层 |
| `u` | 撤销刚才的赞同 / 收藏（3 秒内） | 同左 |
| `z` / `Z` | — | 折叠 / 折叠全部一级回复 |
| `m` | — | 加载更多楼层（滚到底也会自动加载） |
| `r` | 刷新 | 回复选中楼层（`$EDITOR`） |
| `w` | 发主题（`$EDITOR`） | 同左 |
| `i` | 通知 | 同左 |
| `o` / `y` | 浏览器打开 / 复制链接（OSC 52） | 同左，定位到选中楼层 |
| `T` / `D` / `M` | 明暗主题 / 舒适↔紧凑 / 动效开↔减弱（都会记住） | 同左 |
| `Ctrl+-` `Ctrl+=` | — | 正文宽度（默认最多 88 列） |

收藏、浏览历史、私信、草稿、已关注节点：`^K` 输入「收藏」「历史」「私信」「草稿」或点左栏。

</details>

---

## 发主题 / 回复 / 草稿 / 上传

按 `w`（发主题）或在阅读器里按 `r`（回复）会打开 `$VISUAL` / `$EDITOR`（都没设时用 nano / vi，Windows 用记事本）。发主题的模板：

```markdown
---
title: 标题
node: chit-chat
tags: 终端, 分享
---

正文（Markdown）。需要附件就单独一行写：
@upload ~/图片/截图.png
```

保存退出后：内容先存为**本机草稿**（`~/.cache/nlcli/drafts/`），再弹出确认框——发主题时可以在确认框里改节点和标签，`Tab` 补全（节点来自节点列表，标签来自 `/api/v1/tags?q=`）。`⏎` 发出（先上传 `@upload` 文件，替换成图片 / 附件链接），`Esc` 回编辑器继续写，`^S` 存为站内草稿，`^X` 关闭（草稿保留）。没写完的内容随时可在 `^K 草稿` 里继续。

---

## 登录（可选）

浏览、阅读、搜索、浏览历史都**不需要登录**。回复、投票、收藏、通知、私信、草稿同步需要登录态。网页登录有 hCaptcha 人机验证，nl 不绕过它。

推荐**浏览器登录**：验证码在你自己的浏览器里完成，nl 用 PKCE 一次性授权码换取 token（与官方开源 App 同一流程，nl 以自己的名字 `nlcli` 标识，不冒充官方 App）：

```bash
nl login                       # 交互选择，默认浏览器登录
nl login --browser             # 打开提示的 /app-login 链接 → 登录 → 粘贴 nodeloc://auth?code=… 链接
nl login --token '…'           # 直接用 token / nl_session 的值（也可用环境变量 NL_TOKEN）
nl login --cookie '…整行 Cookie…'   # 旧方式：粘贴浏览器 Cookie（也可用 NL_COOKIE）
nl login --password            # 账号密码（站点当前每次登录都要求 hCaptcha，会被拒绝）
nl whoami
nl logout                      # token 方式会在服务器端注销；Cookie 方式只删本机
```

浏览器登录时，页面最后会跳到 `nodeloc://auth?code=…`（浏览器会提示“打开应用”或报错，正常）。复制这个链接粘回终端即可，授权码约 2 分钟内有效。凭据只保存在本机配置目录（Linux `~/.config/nlcli/config.json`，权限 600）。

> ⚠️ **token / Cookie 等同于你的登录态，不要发给别人。** 所有写请求都带 `Idempotency-Key`。

---

## AI / 脚本模式

所有子命令默认输出简洁文本，加 `--json` 输出一行 JSON（字段稳定，时间为 RFC3339），`--fields a,b,c` 只保留需要的字段（`--fields all` 全部）。

```bash
nl feed --node ai --sort hot --json --fields id,title,replies,score
nl topic 119099 --json --max-replies 20 --max-chars 400   # 正文已转为 Markdown 文本
nl topic 119099 --tree
nl search claude --type posts --json
nl nodes --limit 20 --json
nl user Evan --topics --json
nl schema                                                  # 全部命令、参数、字段、是否需登录/是否实测
```

写操作与需登录的读取（**均未经实测**）：

```bash
echo "感谢分享" | nl reply 119099 --to 12
nl post --node chit-chat --title "标题" --tags "终端,分享" --file 正文.md --attach a.png
nl upload a.png                       # 输出可贴进正文的 Markdown
nl drafts [--delete KEY]
nl notifications [--limit 30] [--read] [--read-id N] [--unread-id N]
nl bookmarks [--offset 0 --limit 30]
nl following                          # 已加入节点的主题流
nl vote 1073785 up | down | clear
nl bookmark 1073785 [--remove]
nl checkin [--status] · nl points · nl tip 1073785 5 --note "谢谢"
nl pm [用户名 [--body "…"]]
```

### MCP

```json
{ "mcpServers": { "nodeloc": { "command": "nl", "args": ["mcp"] } } }
```

---

## 性能

实测环境：2 核 ARM64 沙盒，Go 1.26。

| 项目 | 目标 | 实测 |
|---|---|---|
| 首页一帧（绘制 + 逐格差分），180×50，静止 | < 2 ms | **0.31 ms** |
| 选中移动动画帧，180×50 | < 2 ms（选中帧 < 0.6 ms） | **0.38 ms**（未达 0.6 ms 以下的只有 ^K 帧）|
| 阅读器滚动帧，180×50 / 52×40 | < 2 ms | **0.11 ms / 0.035 ms** |
| `^K` 帧（含渐变压暗），180×50 | < 2 ms | **0.92 ms** |
| 打开主题过渡帧，180×50 | < 2 ms | **0.81 ms** |
| 首页 / 选中帧，52×40 | < 2 ms | **0.13 ms / 0.15 ms** |
| 冷启动（有缓存）：进程启动到第一帧写出 | < 50 ms | **≈ 9 ms**（伪终端实测，含 Bubble Tea 启动时的 OSC 11 查询往返）|
| 冷启动（进程内，读缓存 + 排版 + 第一帧） | — | **4.0 ms** |
| 静止时 CPU（10 秒） | 0% | **0.0%**（同条件下 Bubble Tea 自带渲染器 0.4–0.5%） |
| 静止时写出字节 | < 30 B | **0 B** |
| 一次选中移动写出的字节 | < 4 KB/帧 | **≈ 2.8 KB/帧**（约 31 帧，整段动画 88 KB） |
| 每帧内存分配 | 0 | ✗ **未达标**：约 190–230 次 / 帧、7–16 KB（字符串格式化、标记切片）；打开过渡帧 ≈ 390 KB（整屏快照）|

> 基准：`go test -bench . -benchmem ./internal/tui/ ./internal/cell/`；进程实测：`tools/measure.py`；帧耗时浮层：`NL_FPS_HUD=1`；性能剖析：`NL_PROFILE=cpu|mem|trace`。

---

## 测试情况

| 功能 | 状态 |
|---|---|
| 信息流、主题阅读、分页、楼中楼、搜索、节点、用户、标签（匿名 GET） | ✅ 用线上数据快照实测（低频匿名请求，见下）|
| TUI 各屏幕在 40×20 到 180×50、深浅主题下的排版、宽字符不被截半 | ✅ 单元测试 + 真实伪终端截图人工比对设计稿 |
| 逐格差分输出可还原每一帧（模拟终端回放 200 帧） | ✅ 单元测试 |
| 阅读位置记忆、上次读到这里、离线横幅与重试、首次启动、冷启动画面、^K | ✅ 测试 + 截图 |
| 赞同 / 收藏的乐观更新与撤销（撤销不发请求） | ✅ 单元测试（未登录时提示登录） |
| 发主题编辑流程（模板 → 本机草稿 → 确认框 → Tab 补全） | ✅ 用假编辑器实测到确认框为止 |
| **登录、回复、发主题、上传、站内草稿、投票、收藏、通知（JSON）、私信、已关注信息流、签到、打赏** | ⚠️ **未测试**：开发中从未登录。接口与字段取自官方开源 Android App（MIT）和网站前端 JS |
| macOS / Windows / Android 二进制 | ⚠️ 已交叉编译，未在真机运行（Linux arm64 已运行）。Windows 使用 Bubble Tea 自带渲染器（无逐格差分） |

---

## 已知问题与和设计稿的差异

- 写操作全部未经实测，首次使用请先在不重要的地方试一下。
- 每帧仍有内存分配（见性能表）；256 色终端里光晕 / 涟漪 / 渐变压暗没有关掉（设计稿要求关掉），只是被量化成相近颜色。
- 打开主题的过渡是「卡片矩形长大 + 标题沿弹簧移动 + 最后交叉淡入」，节点徽章和作者名没有单独飞行；阅读器楼层卡片的 28ms 逐张淡入简化为整体淡入。
- 新主题推入动画只在轮询（每 2 分钟，用 ETag，没变化时 304）发现新主题且列表停在顶部时触发。
- 阅读器正文默认最多 88 列（规范要求），所以宽屏上比设计稿的静态图更窄。
- 「已关注节点」用的是 `/api/v1/topics?joined=1`（App 的做法）；浏览历史只存在本机（App 源码注释说服务端没有浏览历史）。
- 终端如果开启了“模糊宽度字符按双宽显示”，`│ ● ▲ ─` 这类符号会错位，请关闭该选项。
- 图片、视频只显示占位，按 `o` 到浏览器查看。

## 关于请求频率与 robots.txt

`robots.txt` 对爬虫声明了 `Disallow: /api/`。nl 是给人用的交互式客户端：请求间隔 ≥ 350ms、同一时刻相同请求只发一次、列表缓存 45 秒（之后用 ETag 重新验证）、节点 6 小时，只在你停在某张卡片上 ≥ 120ms 时预取它的正文，头像只取一次用来算颜色（不保存图片）。**请勿用它批量抓取。** 开发与测试只做了少量低频匿名 GET；截图、录屏、基准都跑在本地快照服务器（`tools/fixture_server.py`）上。

## 目录

```
bin/            各平台二进制
docs/           API.md（接口笔记）· FEATURE_GAP.md（与官方 App 的差距）· PERF.md（性能实测）· CHANGELOG.md
shots/          截图与录屏
```

## 环境变量

| 变量 | 作用 |
|---|---|
| `NL_BASE` | 站点地址 |
| `NL_TOKEN` / `NL_COOKIE` | 登录凭据 |
| `NL_NO_CACHE=1` | 关闭缓存 |
| `NL_REDUCED_MOTION=1\|2` | 减弱动效 |
| `NL_FPS=30` | 限制帧率 |
| `NL_RENDERER=tea` | 改用 Bubble Tea 自带渲染器 |
| `NL_NO_AVATARS=1` | 不取头像颜色 |
| `NL_FPS_HUD=1` | 帧耗时浮层 |
| `NL_PROFILE=cpu\|mem\|trace` | 性能剖析 |
| `NL_TIME_STARTUP=1` | 计时启动 |
| `NO_COLOR` | 关闭颜色 |

数据缓存与阅读状态：Linux `~/.cache/nlcli/`。

---

<div align="center">

<sub>nl v0.2.0 · 非官方粉丝作品 · 与 NodeLoc 官方无关</sub>

</div>
