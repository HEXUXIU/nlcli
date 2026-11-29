# NodeLoc 3.0 JSON API — 逆向笔记（非官方）

探测时间：2026-11-28（站点 Alpha，资源版本 `v=b702a1878b`）。方法：抓首页 HTML + `/static/*.js`（app / features / chat / compose / editor / listload / live …），
在源码里找 `api("METHOD", "/api/v1/...")` 调用，再对**只读** GET 接口做了低频（≥0.5 s 间隔）匿名请求验证。
**没有做任何登录或写操作。** 注意 `robots.txt` 写了 `Disallow: /api/`（针对爬虫）；本客户端是给人用的交互客户端，默认带缓存、低频请求。

站点是服务端渲染 HTML + 少量 JS，前端 JS 用的是同一套 `/api/v1` JSON 接口；错误统一为
`{"error":{"code":"...","message":"...","fields":{...}}}`。时间字段是 RFC3339（带微秒和时区，如 `2026-11-28T14:30:26.015247+08:00`）。

## 已验证可用（匿名 GET，200 JSON）

| 用途 | 接口 | 参数 / 备注 |
|---|---|---|
| 首页信息流 | `GET /api/v1/topics` | `sort=latest(默认)\|hot\|rising\|fresh`（fresh=按发帖时间）；`node=<slug>`；`tag=<name>`；`limit=N`；分页 `cursor=<next_cursor>` |
| 节点列表 | `GET /api/v1/nodes` | 299 个节点，`parent_id` 指向 11 个顶层分区；含 topic_count / post_count / member_count / color |
| 节点详情 | `GET /api/v1/nodes/<slug>` | banner、描述等 |
| 节点信息流 | `GET /api/v1/topics?node=<slug>` | 同上，可叠 `sort=hot` |
| 主题 + 回帖 | `GET /api/v1/topics/<id>` | 每页 30 楼；`next_after` 不为 null 时用 `?after=<next_after>`（楼层号）翻页。回帖有 `reply_to_post_number`（嵌套）、`reply_count`、`upvotes/downvotes`、`html`、`kind`(post/action) |
| 用户资料 | `GET /api/v1/users/<username>` | user + stats |
| 用户主题 | `GET /api/v1/users/<username>/topics` | `cursor` 分页 |
| 用户回帖 | `GET /api/v1/users/<username>/posts` | `next_cursor` 是帖子 id |
| 搜索 | `GET /api/v1/search?q=..&type=all\|topics\|posts\|users\|nodes\|tags&page=N` | `has_more`、`next_page` |
| 搜索建议 | `GET /api/v1/search/suggest?q=..&node=&limit=` | queries/topics/users/nodes/tags |
| 标签 | `GET /api/v1/tags` | 也支持 `?q=&node=&limit=`（发帖框用） |
| 表情 | `GET /api/v1/emojis` | 站内表情 → 图片 URL |
| 举报原因 | `GET /api/v1/report-reasons?lang=zh-CN` | |
| OIDC 发现 | `GET /.well-known/openid-configuration` | 仅 authorization_code + PKCE；scope: openid profile email nodeloc.tier |
| RSS | `GET /latest.rss` | |

不存在 / 不可用：`/api/v1/feed`、`/api/v1/latest`、`/latest.json`、`/t/<id>.json`、`?format=json`（Discourse 时代的路径都没了）、`/api/v1/tags/<name>`、`/api/v1/nodes/<slug>/topics`。

## 需要登录（只从 JS 找到，**未测试**）

鉴权：浏览器里是同源 **会话 Cookie**；原生 App 用 `Authorization: Bearer <token>`（token 就是会话 `nl_session` 的值），见下文「登录」。
所有非 GET 请求前端都带 `Idempotency-Key: <uuid>`（能量相关接口强制要求），可选 `X-Time-Zone`。没看到 CSRF token。
`GET /api/v1/me` 匿名返回 401 `unauthorized`，可用来校验 Cookie。

| 动作 | 接口 | Body |
|---|---|---|
| 当前用户 | `GET /api/v1/me` | |
| 回复主题 / 回复某楼 | `POST /api/v1/topics/<id>/posts` | `{"raw":"markdown","reply_to_post_number":N?}` |
| 发主题 | `POST /api/v1/topics` | compose.js 表单字段（title/node/tags/raw…），未细化 |
| 赞同/反对/取消 | `PUT /api/v1/posts/<post_id>/vote` | `{"value":1\|-1\|0,"from":"topic"\|"feed"}` → `{upvotes,downvotes,viewer_vote}` |
| 收藏 | `PUT`/`DELETE /api/v1/posts/<post_id>/bookmark` | |
| 签到状态 / 签到 | `GET` / `POST /api/v1/checkin` | 返回 `checked_in_today` / `balance` |
| 能量余额 | `GET /api/v1/points` | `balance`、`transfer{min,max}` |
| 打赏 | `POST /api/v1/posts/<post_id>/tips` | `{"amount":N,"note":""}` |
| 转能量 | `POST /api/v1/points/transfers` | `{"to":"user","amount":N,"memo":""}` |
| 通知面板 | `GET /notifications/panel` | 返回 HTML 片段 |
| 通知已读 | `POST /api/v1/notifications/read` | `{}` 全部 / `{"id":N}` |
| 通知推送 | `GET /api/v1/notifications/stream` | SSE，事件 `unread` |
| 聊天列表 | `GET /api/v1/chat` | channels / groups / directs |
| 聊天未读 | `GET /api/v1/chat/unread` | `unread_count` |
| 私信会话列表 | `GET /api/v1/messages?limit=50&before=&before_id=` | |
| 私信消息 | `GET /api/v1/messages/<username>?limit=N&before=<id>` | |
| 发私信 | `POST /api/v1/messages/<username>` | `{"raw":"..."}` |
| 频道消息 | `GET`/`POST /api/v1/chat/channels/<id>/messages` | `{"raw":"..."}` |
| 关注主题 | `PUT /api/v1/topics/<id>/follow` | `{"level":...}` |
| 加入/退出节点 | `PUT`/`DELETE /api/v1/nodes/<slug>/membership` | |
| 关注标签 | `PUT`/`DELETE /api/v1/tags/<name>/follow` | |
| 原文 | `GET /api/v1/posts/<post_id>/raw` | |
| 抽奖 / 红包信息 | `GET /api/v1/posts/<id>/lottery`、`GET /api/v1/topics/<id>/red-envelope` | |

## 登录（2026-11-29 读官方 Android 源码 + 匿名探测）

来源：官方开源 App `github.com/nodeloc/nodeloc-android`（**MIT License**，Copyright (c) 2026 NodeLoc；读的是 main @ `fc4cecf`，2026-11-29），
主要文件 `app/src/main/java/com/nodeloc/app/core/network/AuthService.kt`、`Captcha.kt`、`NodelocApi.kt`、`Config.kt`。

**Token 类型**：登录/换码接口返回 `{"token":"…","user":{…},"trust_token"?}`。`token` 是会话本身的 `nl_session` 值，之后每个请求带
`Authorization: Bearer <token>`（只发给站点自己的 host）。**没有 refresh token / 刷新流程**（源码注释 “Nothing to refresh: a bearer token carries no CSRF pair”）；
401 即会话失效，需重新登录。没有 client id/secret；App 自己生成的每安装 UUID `clientId` 只用于推送设备注册。

**请求头**：App 发 `User-Agent: NodeLoc/<版本> (Android <ver>; <code>)`，服务端用 UA 区分 App 世代（`okhttp/…` 会被当成 1.x 返回 410）。
App 会删除 `Sec-Fetch-*` 头——源码注释：“Sign-in answers carry the token only when the request does not look like a browser's”。
另外 `Accept: application/json`、`Accept-Language`、写请求 JSON body（空 body 也要发 `{}`）。nl **不冒充官方 UA**，用 `nlcli/<ver> (unofficial NodeLoc terminal client)`，
token 请求不带 Origin/Referer/Sec-Fetch。

| 用途 | 接口 | Body / 说明 | 匿名探测 |
|---|---|---|---|
| 人机验证配置 | `GET /api/v1/auth/captcha` | 当前：`enabled:true, provider:hcaptcha, login_mode:"always", actions:{login,register,register_code,password_reset:true}` | 200 |
| 第三方登录列表 | `GET /api/v1/auth/providers` | google / github / twitter(X) / apple / telegram，`apple_native:true` | 200 |
| 账号密码登录 | `POST /api/v1/auth/login` | `{"login","password","code"?,"trust_device":bool,"captcha"?,"device"}`；可选头 `X-Nodeloc-Trust: <trust_token>`；错误码 `second_factor_required` / `second_factor_invalid` / `captcha_required` / `captcha_invalid` | GET→405（存在） |
| 浏览器登录（App 用） | `GET /login?app=android&redirect_uri=nodeloc://auth&code_challenge=<S256>` | 服务器 303 到 `/app-login?code_challenge=…`，**忽略 app 与 redirect_uri**（换成 `app=cli`、`redirect_uri=http://127.0.0.1…` 结果相同）；未登录再跳 `/login?next=/app-login`；登录后回到 `nodeloc://auth?code=…`（或 `?error=cancelled`） | 303 |
| 换 token | `POST /api/v1/auth/app/exchange` | `{"code","code_verifier","device"}`；code 约 2 分钟有效（源码注释） | GET→405 |
| 注销 | `POST /api/v1/auth/logout` | `Authorization: Bearer <token>`，body `{}` | GET→405 |
| 重新验证 | `POST /api/v1/me/reauth` | `{"password"}`（敏感设置前） | 未测 |

**结论**：
- 账号密码登录对 App **同样要 hCaptcha**（`login_mode=always`），App 是在 WebView 里弹 hCaptcha 拿 token。终端无法合规完成，nl 不绕过。
  若站方把 `login_mode` 改为 `after_failures`，`nl login --password` 首次可免验证码。
- **可用的干净方法：浏览器 + PKCE 换码**。人机验证由用户在自己的浏览器里完成；nl 只拿一次性 code + verifier 换 token。
  不足：回跳地址固定为 `nodeloc://auth`，没有回环（loopback）或设备码，用户需手动复制该链接。
- OAuth/OIDC（`/.well-known/openid-configuration`）：authorize `/oauth-provider/authorize`、token `/oauth-provider/token`、userinfo、revoke `/oauth-provider/revoke`、end_session `/oauth-provider/logout`；
  只有 `authorization_code`（+S256），token 端点只支持 `client_secret_post/basic`（机密客户端），scope 仅 `openid profile email nodeloc.tier`——**是给第三方网站“用 NodeLoc 账号登录”的，不授予论坛读写**，也没有设备码流程。
  应用管理页 `/oauth/apps`（`/oauth-provider/applications` 301 过去）需登录；未找到公开开发者文档，能否个人自助注册未确认。
  2026-11-26 公告（t/119593）只是要求 AI 中转站推广须接入 NodeLoc OAuth，不涉及 API 授权。
- `nodeloc-apps-cli` 的设备码登录拿到的 key 只用于发布小应用（`Api-Key`/`Api-Username`），不能读写论坛。

### nl 的实现（internal/api/auth.go、internal/cli/run.go）
- `nl login --browser`（交互默认）：生成 PKCE verifier，打印 `https://www.nodeloc.com/app-login?code_challenge=…`，用户粘贴 `nodeloc://auth?code=…`（或纯 code）→ `POST /api/v1/auth/app/exchange`，`device="nl CLI (<os>/<arch>)"`。
- `nl login --password [--user …] [--code …]`：先查 `/api/v1/auth/captcha`，要求验证码就直接拒绝；支持 2FA 提示；`trust_device=false`。
- `nl login --token <t>`：直接用 bearer token / `nl_session` 值（`GET /api/v1/me` 校验）。`NL_TOKEN` 环境变量同效。
- `nl login --cookie`：原方式保留。
- token 存 `~/.config/nlcli/config.json` 的 `token` 字段，0600（临时文件 + rename）。有 token 时优先用 Bearer，不再带 Cookie。
- `nl logout`：token 方式先 `POST /api/v1/auth/logout` 服务端注销再删本地；Cookie 方式只删本地（避免把浏览器会话一起登出）。

### App 里其他写接口（与上表一致或补充）
回复 `POST /api/v1/topics/{id}/posts {"raw","reply_to_post_number"?}`；投票 `PUT /api/v1/posts/{id}/vote {"value":1|-1|0,"emoji"?,"from":"feed"?}`；
收藏 `PUT|DELETE /api/v1/posts/{id}/bookmark`（另有 `/bookmark-folders`、`/bookmarks/move|remove`、`GET /saved`）；签到 `GET|POST /api/v1/checkin`；
通知 **`GET /api/v1/notifications?limit=N`（JSON，含 `unread`）**、`POST /api/v1/notifications/read {"id"?}`、`POST /api/v1/notifications/unread`、SSE `GET /api/v1/notifications/stream`。
完整差距见 `docs/FEATURE_GAP.md`。

## v0.2 新接入（来自官方 Android App 源码 `ApiModels.kt` / `PersonalApi.kt` / `DiscourseClient.kt`，JSON 为 snake_case；**均未实测**）

| 用途 | 接口 | 请求 / 返回 |
|---|---|---|
| 通知列表 | `GET /api/v1/notifications?limit=1..50` | `{notifications:[{id,kind,actor,actor_count,post_id,topic_id,topic_title,post_number,data,read,created_at}],unread,next_before}`；`limit=1` 只取未读数 |
| 标为已读 / 未读 | `POST /api/v1/notifications/read` · `POST /api/v1/notifications/unread` | `{"id":N}`（read 不带 id = 全部） |
| 个性化信息流 | `GET /api/v1/feed/personal?offset=` | 主题列表 |
| 已加入节点的信息流 | `GET /api/v1/topics?joined=1&cursor=` | 主题列表（App 的「关注」页） |
| 收藏列表 | `GET /api/v1/saved?offset=&limit=` | `{bookmarks:[{id,post_id,post_number,topic_id,topic_title,excerpt,author,node_slug,created_at,folder_id,note}],total,next_offset}` |
| 发主题 | `POST /api/v1/topics` | `{"node","title","raw","tags":[…]}` → `{topic:{id},post:{id},held}`（`held` = 进入审核） |
| 草稿 | `GET /api/v1/drafts` · `PUT /api/v1/drafts/<key>` · `DELETE /api/v1/drafts/<key>` | `{drafts:[{key,data,updated_at,device,…}],limit}`；PUT body `{"data":{node,title,raw,tags,…},"device":"pc"}`；新主题 key 形如 `new_topic:<base36 毫秒><6 位随机>`（compose.js） |
| 上传 | `POST /api/v1/uploads`（multipart） | 字段 `kind=image|attachment`、`file` → `{upload:{id,url,width,height,image,filename,size}}` |
| 私信会话 | `GET /api/v1/messages?limit=50` | `{conversations:[{id,with,avatar,excerpt,last_kind,last_from_me,unread_count,muted,last_message_at}],unread_count}` |
| 私信消息 | `GET /api/v1/messages/<user>?limit=N` · `POST …` `{"raw"}` | `{messages:[{id,from_me,sender,html,created_at,deleted}],next_before,…}` |
| 标签补全 | `GET /api/v1/tags?q=&node=&limit=` | 匿名可用 |

缓存：列表 / 主题 / 节点等匿名 GET 存在 `~/.cache/nlcli/http/`，保存 `ETag` / `Last-Modified`，过期后带 `If-None-Match` / `If-Modified-Since` 重新验证（304 不传正文）；时间戳以 Unix 毫秒存储。
