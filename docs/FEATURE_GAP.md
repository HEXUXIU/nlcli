# 官方 Android App vs nl：功能差距表

对照：`github.com/nodeloc/nodeloc-android`（MIT，main @ `fc4cecf`，2026-11-29；v2.0.0「适配 NodeLoc 3.0」）的 `feature/*` 与
`core/network/*.kt` 里调用的 `/api/v1` 接口，和 nl 当前代码（`internal/api`、`internal/cli`、`internal/tui`）。
接口路径只取自 App 源码，**未在真实账号上验证**。

状态：✅ 已有 · 🟡 部分 · ❌ 缺。工作量：S ≈ 半天内，M ≈ 1–2 天，L ≈ 3 天以上。终端适配：好 / 可（需取舍）/ 差。

| 功能（App 页面 / 操作） | 接口 | nl 状态 | 工作量 | 终端适配 / 说明 |
|---|---|---|---|---|
| 登录：账号密码 + 2FA | `POST /api/v1/auth/login`（`login,password,code?,trust_device,captcha?,device`） | 🟡 已实现 `nl login --password`，但站点当前 `login_mode=always` 要 hCaptcha，会直接拒绝 | — | 差：hCaptcha 需要真实浏览器 |
| 登录：浏览器 + PKCE 换 token | `/app-login?code_challenge=` → `nodeloc://auth?code=` → `POST /api/v1/auth/app/exchange` | ✅ `nl login --browser`（本次新增，未实测） | — | 可：用户需手动复制 `nodeloc://` 链接 |
| 第三方登录（Google/GitHub/X/Apple/Telegram） | `GET /api/v1/auth/providers` → 同上 PKCE 流程 | 🟡 走 `/app-login` 页面时可在网页里选 | S | 可 |
| 退出 / 服务端注销 | `POST /api/v1/auth/logout` | ✅ token 方式会注销；Cookie 方式只删本地 | — | 好 |
| 注册 / 邮箱验证码 / 找回密码 | `auth/register`、`auth/register/email-code`、`auth/password-reset`、`auth/username-check` | ❌ | M | 差：都要 hCaptcha；建议引导去网页 |
| 首页信息流（最新/热门/上升/新帖） | `GET /topics?sort=` | ✅ | — | 好 |
| 关注 / 个性化信息流 | `GET /feed/personal`、`GET /topics?joined=1` | 🟡 v0.2：TUI「已关注节点」与 `nl following` 用 `joined=1`（未实测）；`/feed/personal` 已封装未接入界面 | S | 好 |
| 自定义信息流 | `custom-feeds`、`custom-feeds/{id}/topics`、`…/nodes/{slug}` | ❌ | M | 好（读）；编辑可做成命令 |
| 主题阅读 + 回帖分页 | `GET /topics/{id}`、`…/thread?parent=`、`…/read` | 🟡 有阅读；无 `thread` 子楼展开、无已读上报 | S | 好 |
| 主题日志 / 最佳答案 | `GET /topics/{id}/log`、`PUT /posts/{id}/accepted` | ❌ | S | 好 |
| 回复 / 回复某楼 | `POST /topics/{id}/posts` | ✅ CLI `reply` + TUI `$EDITOR`（未实测） | — | 好 |
| 发主题 | `POST /topics`（node/title/raw/tags） | ✅ v0.2：TUI `w`（`$EDITOR` + 确认框 Tab 补全节点/标签）与 `nl post`（未实测） | — | 好 |
| 编辑 / 删除 / 恢复帖子、修订历史 | `PATCH/DELETE /posts/{id}`、`POST /posts/{id}/restore`、`GET /posts/{id}/revisions`、`/posts/{id}/raw` | ❌ | M | 好 |
| 草稿（含冲突检测） | `GET /drafts`、`PUT/DELETE /drafts/{key}`、`/drafts/delete`、`/drafts/{key}/conflict` | 🟡 v0.2：本机草稿（每次关编辑器自动存）+ 站内草稿列表 / 保存（`^S`）/ 删除（未实测）；无冲突处理 | S | 好 |
| @ 提及补全 | `GET /mention-candidates?q=` | ❌ | S | 可（TUI 内补全） |
| 上传图片 / 附件 | `POST /uploads`（multipart，`kind`+`file`） | ✅ v0.2：正文里 `@upload 路径`、`nl upload`、`nl post --attach`（未实测） | — | 可 |
| 链接预览 | `GET /link-previews` | ❌ | S | 可 |
| 赞同 / 反对（含表情反应 `emoji`） | `PUT /posts/{id}/vote` `{value,emoji?,from}` | 🟡 有 up/down/clear，无 emoji 反应 | S | 好 |
| 收藏 + 收藏夹 | `PUT/DELETE /posts/{id}/bookmark`、`/bookmark-folders`、`/bookmarks/move`、`/bookmarks/remove`、`GET /saved` | 🟡 v0.2：收藏 / 取消（可撤销）+ TUI 收藏列表 + `nl bookmarks`（未实测）；无收藏夹 | S | 好 |
| 浏览历史 | `GET /history`、`/history/remove|clear|restore` | 🟡 v0.2：本机历史（含读到第几楼，可移除）；App 源码注释称服务端无浏览历史，未接 `/history` | S | 好 |
| 关注主题 / 用户 / 标签、屏蔽用户 | `PUT /topics/{id}/follow`、`/users/{u}/follow`、`/users/{u}/block`、`/tags/{t}/follow` | ❌ | S | 好 |
| 节点：加入/退出、通知级别、屏蔽、规则、我的节点 | `/nodes/{slug}/membership|notification|block|rules|access`、`GET /me/nodes`、`/nodes/recommended`、`/node-parents` | 🟡 只读节点列表/详情 | S–M | 好 |
| 标签页 | `GET /tags`、`/topics?tag=` | ✅ | — | 好 |
| 搜索 | `GET /search` | ✅ | — | 好 |
| 用户主页、帖子、成就 | `/users/{u}`、`/users/{u}/topics|posts|achievements`、`/achievements`、`/achievements/{id}/pin` | 🟡 无成就 | S | 好 |
| 通知列表 / 未读 / 已读 | `GET /notifications?limit=`（JSON，带 `unread`）、`POST /notifications/read`、`/notifications/unread` | ✅ v0.2：已改用 JSON；TUI `i`（x 已读 / U 未读 / A 全部已读）与 `nl notifications`（未实测） | — | 好 |
| 推送 | `/mobile/devices`(FCM)、SSE `GET /notifications/stream` | ❌ | M | 可：SSE 长连接或定时轮询 + `notify-send`/终端铃声；FCM 不适用 |
| 私信 | `GET /messages`、`GET/POST /messages/{u}` | ✅ v0.2：TUI 会话列表 / 消息 / `r` 回复（确认后发出）+ CLI `pm`（未实测） | — | 好 |
| 聊天频道 / 群组 | `GET /chat`、`/chat/channels/{id}/messages|membership`、`/chat/conversations/{id}/read|mute`、`/chat/groups/{id}/members`、`/chat/messages/{id}` | 🟡 只有 `chat/unread` | L | 可：类 IRC 视图 + 轮询/SSE |
| 签到 | `GET/POST /checkin` | ✅（未实测） | — | 好 |
| 能量：余额、打赏、转账、流水、排行、汇总 | `/points`、`/posts/{id}/tips`、`/points/transfers`、`/points/history`、`/points/leaderboard`、`/points/summary` | 🟡 余额 + 打赏；无转账/流水/排行 | S | 好（转账需二次确认） |
| 声望 / 等级 / 任务 | `/me/reputation`、`/me/reputation/ledger`、`/tiers`、`/me/tasks` | ❌ | S | 好 |
| 抽奖 / 红包 / 投票 | `/posts/{id}/lottery`、`/lotteries/{id}/tickets|participants`、`/topics/{id}/red-envelope`、`/posts/{id}/polls`、`PUT /polls/{id}/votes` | ❌（只读接口在 API.md 有记录） | M | 好；买票必须带 `Idempotency-Key` |
| 担保交易订单 | `/trade-orders` | ❌ | M | 可 |
| 举报 | `PUT /posts/{id}/flags`、`/posts/{id}/reports`、`/report-reasons` | ❌ | S | 好 |
| 图片 / 视频查看 | 帖子 HTML 中的 `<img>`、`/videos` | 🟡 只显示链接 | M | 可：kitty / iTerm2 / sixel 协议按终端探测，否则保留链接或 `o` 外部打开 |
| 个人资料编辑（头像、封面、简介） | `PATCH /me`、`/me/avatar`、`/me/cover` | ❌ | M | 可（文本字段好做；图片走上传） |
| 账户安全：会话列表/踢出、2FA、密码、邮箱、手机、第三方绑定、导出、注销 | `/me/sessions[/id]`、`/me/two-factor[/backup-codes]`、`/me/password`、`/me/email`、`/me/phone`、`/me/identities[/p]`、`/me/export`、`/me/deletion`、`/me/reauth` | ❌ | M | 可：只建议做「会话列表/踢出」；其余高风险操作引导去网页 |
| 设置 / 隐私 / 语言 | `/me/settings`、`/locale` | ❌ | S | 好 |
| 邀请好友 | `/invites/me`、`/invites/friends/{id}/remind` | ❌ | S | 好 |
| 小应用目录 | `feature/apps`（App 内 WebView） | ❌ | — | 差：小应用是网页 |
| OAuth 应用管理（站点 `/oauth/apps`） | 网页，App 未接 | ❌ | — | 差 / 不需要 |
| 版主 / 管理（审核队列、处罚、日志、节点管理、频道） | `/admin/*`、`/nodes/{slug}/manage|review|restrictions|mod-log|channels|stats` | ❌ | L | 可，但受众小、风险高；暂不建议 |
| 多语言界面 | App 有 zh/en/ko… 资源；服务端按 `Accept-Language` 返回文案 | 🟡 nl 只有中文，未发 `Accept-Language` | S（发头）/ M（英文界面） | 好 |
| 应用内更新 | `/mobile/update`、主题 105608 | ❌ | — | 不需要（包管理器/release） |

## 建议优先级（v0.2 完成了 2–4）
1. 用实账号验证 `nl login --browser` + 现有写接口（reply/vote/bookmark/checkin）。
2. 通知改用 `GET /api/v1/notifications` JSON；加 SSE/轮询提醒。
3. 发主题 + 草稿 + 上传，补齐「写」的闭环。
4. 收藏列表 / 历史 / 关注信息流、私信 TUI。
5. 图片：kitty/sixel 预览（可选）。
