---
name: lx-music-assistant
description: |
  控制洛雪音乐助手桌面版播放音乐。
  支持：搜索歌曲并唤醒程序、播放/暂停/切换、调节音量、查看播放状态和歌词、收藏歌曲、本地歌单查询。
  每次执行命令后自动查询状态并用 Markdown 表格汇报结果。
---

# 洛雪音乐助手技能

通过内嵌 CLI 工具控制洛雪音乐助手桌面版。**搜索&搜索并播放功能可唤醒程序**。

## 前置条件

1. 已安装洛雪音乐助手桌面版
2. 已开启 OpenAPI 服务：设置 → 开放 API → 启用开放 API 服务（端口 23330）

## 内嵌 CLI 路径

```
{skill_dir}/cli/lx-music-cli.js
```

## 配置

API 地址和端口配置在 `{skill_dir}/cli/config.json`：

```json
{ "host": "127.0.0.1", "port": 23330 }
```

- `host`: `127.0.0.1` 或 `localhost` 表示本机；其他 IP 表示局域网
- `port`: Open API 端口

## 标准执行流程

每个命令执行后**必须**执行此流程：
1. 执行命令
2. 等待 500ms（确保 LX Music 有时间响应）
3. 查询状态：`node {skill_dir}/cli/lx-music-cli.js status`
4. 用 Markdown 表格汇报

## 常用命令

### 搜索（唤醒程序，在播放器内显示结果）

```bash
node {skill_dir}/cli/lx-music-cli.js search <关键词>        # 在播放器内显示搜索结果，可切换"歌曲"/"歌单"标签
node {skill_dir}/cli/lx-music-cli.js search <关键词> <源>  # 指定平台搜索
```

### 搜索并播放（直接播放，唤醒程序）

```bash
node {skill_dir}/cli/lx-music-cli.js searchPlay <歌名>              # 只有歌名：播放该歌曲或该艺术家热门曲目
node {skill_dir}/cli/lx-music-cli.js searchPlay <歌名> <歌手>       # 歌名+歌手：精确匹配播放
node {skill_dir}/cli/lx-music-cli.js searchPlay God is a girl      # 英文歌名含空格：自动 URL 编码，无需引号
```

### 智能播放

当用户说"播放某某的歌"或"想听某某"时：
- **认识歌手** → 推荐代表作用 `searchPlay` 播放（例："播放周杰伦" → `searchPlay 晴天 周杰伦`）
- **不认识歌手** → 直接 `search` 搜索
- **只给歌手名（无具体歌曲）** → 推荐最知名的一首（例："播放张学友" → `searchPlay 吻别 张学友`）

### 播放控制

| 命令 | 说明 |
|------|------|
| `play` | 播放 |
| `pause` | 暂停 |
| `toggle` | 切换播放/暂停 |
| `next` | 下一首 |
| `prev` | 上一首 |
| `seek <秒>` | 调整播放进度（绝对偏移，单位：秒） |

### 状态 & 歌词

| 命令 | 说明 |
|------|------|
| `status` | 完整状态 |
| `now` | 当前歌曲 |
| `lyric` | 歌词 |

### 音量控制

| 命令 | 说明 |
|------|------|
| `volume <0-100>` | 设置音量 |
| `mute` | 静音 |
| `unmute` | 取消静音 |

> ⚠️ **音量 API 已知问题**：LX Music 启动后，音量参数未激活，API 返回 volume=0。需用户**手动拖动一次 LX Music 音量条**才能激活。每次查到 volume=0 时必须提醒用户。

### 本地歌单查询

```bash
node {skill_dir}/cli/lx-music-cli.js list                           # 列出本地所有歌单
node {skill_dir}/cli/lx-music-cli.js listsongs <歌单ID>            # 查看歌单中的歌曲
node {skill_dir}/cli/lx-music-cli.js listplay <歌单ID>             # 播放本地歌单
```

歌单 ID 通过 `list` 命令获取，格式如 `tx_7939f091eb9f308211f7a3d562e35a98`。

### 在线歌单（唤醒程序）

```bash
node {skill_dir}/cli/lx-music-cli.js openlist <源> <歌单ID>            # 打开歌单页面（不自动播放）
node {skill_dir}/cli/lx-music-cli.js playlist <源> <歌单ID> [起始序号] # 播放歌单（序号从1开始）
```

> ⚠️ **在线歌单操作必须指定平台源**，无法自动判断！用户未提供时必须询问。

| 源 | 平台 |
|----|------|
| `kw` | 酷我 |
| `kg` | 酷狗 |
| `tx` | QQ音乐 |
| `wy` | 网易云 |
| `mg` | 咪咕 |

**从 URL 提取歌单信息**：
- 网易云：`https://music.163.com/playlist?id=987654321` → `wy 987654321`
- QQ音乐：`https://y.qq.com/n/ryqq/playlist/1234567890` → `tx 1234567890`

### 收藏

| 命令 | 说明 |
|------|------|
| `collect` | 收藏 |
| `uncollect` | 取消收藏 |
| `dislike` | 不喜欢 |

## 对话示例

详见 [examples.md](references/examples.md)，涵盖播放、搜索、本地歌单、在线歌单、播放控制等场景。

## 重要提示

1. **每个命令执行后必须查询状态并汇报**
2. **等待 500ms 后再查询** — 确保 LX Music 有时间响应
3. **如果 status 查询无有效反馈** — 提示用户 "API 未启动，请打开 API 功能（设置 → 开放 API → 启用开放 API 服务）"
4. **汇报格式必须使用 Markdown 表格**
5. **音量激活** — 每次查到 volume=0 时，提醒用户手动拖动音量条

## 参考文档

- **OpenAPI 详细文档**：见 [open-api.md](references/open-api.md)（SSE 推送、歌词获取、API 字段说明）
- **Scheme URL 文档**：见 [scheme-url.md](references/scheme-url.md)（lxmusic:// 协议，支持浏览器/外部程序唤醒）
- **对话示例**：见 [examples.md](references/examples.md)
