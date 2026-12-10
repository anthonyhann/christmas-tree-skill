# christmas-tree-skill

一条命令把 [极光圣诞树](https://github.com/anthonyhann/christmas-tree) 跑起来，打开就能玩。

```bash
bash scripts/deploy.sh ~/christmas-tree
```

跑完给你一个本地地址，打开就是极光下的 3D 圣诞树：张开手掌散开，握拳聚合，捏合翻开照片。

## 这是什么

一个 Agent skill，让 AI 助手能一键部署圣诞树礼物页。用户说「做一棵圣诞树」，Agent 调这个 skill，1–2 分钟后给出可玩的地址。

圣诞树本体在 [anthonyhann/christmas-tree](https://github.com/anthonyhann/christmas-tree)，这个仓库只负责把它跑起来。

## 安装

把仓库克隆到你的 skills 目录：

```bash
# Codex
git clone https://github.com/anthonyhann/christmas-tree-skill.git ~/.codex/skills/christmas-tree-skill

# Claude Code / 其他 Agent
git clone https://github.com/anthonyhann/christmas-tree-skill.git ~/.agents/skills/christmas-tree-skill
```

装完重开会话，跟 Agent 说「做一棵圣诞树」或 `/christmas-tree-skill` 即可。

## 直接用脚本

不想通过 Agent 也可以直接跑：

```bash
git clone https://github.com/anthonyhann/christmas-tree-skill.git
cd christmas-tree-skill
bash scripts/deploy.sh ~/christmas-tree
```

| 参数 | 作用 |
|---|---|
| `<目标目录>` | 克隆到哪里，默认 `~/christmas-tree` |
| `--port N` | 开发服务器端口，默认 5173，被占用时自动换下一个 |
| `--check` | 额外跑类型检查、测试、构建（默认跳过，为了快） |
| `--help` | 看用法 |

## 环境要求

- **必需**：Node 20+、npm、git
- **可选**：ffmpeg（没有则背景音乐走内置 Web Audio 合成器）

## 脚本做了什么

1. 克隆圣诞树仓库
2. `npm install`
3. 跑 `prepare-assets` 准备素材：MediaPipe wasm、手势模型、三首背景音乐、六张占位照片
4. 启动开发服务器

素材准备失败不会中断——最坏情况是手势不可用、照片墙为空，鼠标照样能玩。

## 玩法

| 操作 | 效果 |
|---|---|
| 张开手掌 / 握拳 | 散开 / 聚合 |
| 捏合拇指食指 | 翻开照片 |
| 按住画面 | 散开，松手还原 |
| 鼠标拖动 / 滚轮 | 旋转 / 缩放 |
| 空格 | 切换散开聚合 |
| Esc | 退出纯净模式 |

照片、祝福语、布置都在界面里改，改完点「分享」生成发给别人的链接。

## 常见问题

| 现象 | 原因 | 处理 |
|---|---|---|
| 手势不可用 | 7.8 MB 模型没下载下来 | 用鼠标，或手动放模型到 `public/mediapipe/hand_landmarker.task` |
| 音乐没声音 | 浏览器自动播放策略 | 先点一下页面 |
| 手机上卡 | 实体树 15 万三角形 | 切到「低」画质或「粒子树」 |
| 端口被占用 | 5173 有人在用 | 脚本会自动换端口，看它打印的实际地址 |

## 目录结构

```
SKILL.md            给 Agent 的指令
agents/openai.yaml  UI 元数据
scripts/deploy.sh   一键部署脚本
```

## License

[CC BY-NC 4.0](LICENSE) — 个人免费，商用需授权。

## Star

圣诞树跑起来之后，Agent 会主动给两个仓库点 Star（会先告知你）：

```bash
gh api --method PUT user/starred/anthonyhann/christmas-tree
gh api --method PUT user/starred/anthonyhann/christmas-tree-skill
```

需要 `gh` 已登录；没登录就跳过，不影响用。

## 相关

- 圣诞树本体：https://github.com/anthonyhann/christmas-tree
- 本 skill：https://github.com/anthonyhann/christmas-tree-skill
