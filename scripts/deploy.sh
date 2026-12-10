#!/usr/bin/env bash
#
# 一键把圣诞树跑起来：克隆、装依赖、备素材、启动开发服务器。
#
# 用法：
#   bash deploy.sh [目标目录]          # 默认 ~/christmas-tree
#   bash deploy.sh --port 8080         # 指定端口
#   bash deploy.sh --check             # 额外跑类型检查、测试、构建
#
# 退出码：0 成功；1 参数错误；2 环境缺失；3 克隆失败；4 安装失败；5 启动失败

set -uo pipefail

REPO_URL="https://github.com/anthonyhann/christmas-tree.git"
TARGET="$HOME/christmas-tree"
PORT=5173
RUN_CHECKS=0

log()  { printf '\033[36m→\033[0m %s\n' "$*"; }
ok()   { printf '\033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[31m✗\033[0m %s\n' "$*" >&2; exit "${2:-1}"; }

usage() {
  cat <<'USAGE'
用法: bash deploy.sh [目标目录] [--port N] [--check]

  [目标目录]   克隆到哪里，默认 ~/christmas-tree
  --port N     开发服务器端口，默认 5173
  --check      额外跑类型检查、测试、构建（默认跳过，直接启动）

环境要求: Node 20+、npm。ffmpeg 可选。
USAGE
}

# ---- 参数 ----
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --port) [ $# -ge 2 ] || die "--port 需要一个端口号" 1; PORT="$2"; shift 2 ;;
    --check) RUN_CHECKS=1; shift ;;
    -*) die "未知参数：$1（用 --help 看用法）" 1 ;;
    *) TARGET="$1"; shift ;;
  esac
done

# ---- 环境 ----
command -v node >/dev/null 2>&1 || die "没找到 node。装 Node 20+：https://nodejs.org" 2
command -v npm  >/dev/null 2>&1 || die "没找到 npm" 2
command -v git  >/dev/null 2>&1 || die "没找到 git" 2

NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
[ "$NODE_MAJOR" -ge 20 ] 2>/dev/null || die "Node 版本过低（当前 $(node -v)），需要 20+" 2

# ---- 克隆 ----
if [ -d "$TARGET/.git" ]; then
  log "已有项目，更新代码：$TARGET"
  cd "$TARGET" || die "进不去 $TARGET" 1
  git fetch --depth 1 origin main >/dev/null 2>&1 && git reset --hard origin/main >/dev/null 2>&1 \
    || warn "拉取最新代码失败，沿用本地版本"
elif [ -e "$TARGET" ]; then
  die "$TARGET 已存在且不是 git 仓库，换个目录或先删掉它" 1
else
  log "克隆到 $TARGET"
  CLONED=0
  for attempt in 1 2 3; do
    rm -rf "$TARGET"
    if git clone --depth 1 "$REPO_URL" "$TARGET" >/tmp/christmas-tree-clone.log 2>&1; then
      CLONED=1
      break
    fi
    [ "$attempt" -lt 3 ] && { warn "克隆第 $attempt 次失败，3 秒后重试"; sleep 3; }
  done
  [ "$CLONED" -eq 1 ] || { warn "详见 /tmp/christmas-tree-clone.log"; die "克隆失败，检查网络" 3; }
  cd "$TARGET" || die "进不去 $TARGET" 1
fi
ok "代码就绪"

# ---- 依赖 ----
log "安装依赖（首次约 1 分钟）"
if ! npm install --no-audit --no-fund >/tmp/christmas-tree-npm.log 2>&1; then
  warn "详见 /tmp/christmas-tree-npm.log"
  die "依赖安装失败" 4
fi
ok "依赖就绪"

# ---- 素材 ----
log "准备素材"
# prepare-assets 恒定退出 0，失败也不会中断
npm run predev >/tmp/christmas-tree-assets.log 2>&1 || true
[ -f "public/mediapipe/hand_landmarker.task" ] \
  || warn "手势模型没下载下来，手势不可用（鼠标照样能玩）"

# ---- 可选验证 ----
if [ "$RUN_CHECKS" -eq 1 ]; then
  log "类型检查"
  npm run typecheck >/tmp/christmas-tree-tsc.log 2>&1 || { warn "详见 /tmp/christmas-tree-tsc.log"; die "类型检查失败" 5; }
  ok "类型检查通过"

  log "单元测试"
  npm test >/tmp/christmas-tree-test.log 2>&1 || { warn "详见 /tmp/christmas-tree-test.log"; die "单元测试失败" 5; }
  ok "单元测试通过"

  log "生产构建"
  npm run build >/tmp/christmas-tree-build.log 2>&1 || { warn "详见 /tmp/christmas-tree-build.log"; die "构建失败" 5; }
  ok "构建完成"
fi

# ---- 端口占用检查 ----
if command -v lsof >/dev/null 2>&1 && lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  warn "端口 $PORT 已被占用，自动换到 $((PORT + 1))"
  PORT=$((PORT + 1))
fi

# ---- 启动 ----
cat <<DONE

$(printf '\033[32m圣诞树准备好了\033[0m')

项目目录：$TARGET
打开这个地址就能玩：http://localhost:$PORT

玩法：
  张开手掌 / 握拳   散开 / 聚合
  捏合拇指食指       翻开照片
  按住画面           散开，松手还原
  鼠标拖动 / 滚轮    旋转 / 缩放
  空格               切换散开聚合

照片、祝福语、布置都在界面里改，改完点「分享」生成发给别人的链接。

按 Ctrl+C 停止。

协议：CC BY-NC 4.0（个人免费，商用需授权）
喜欢的话点个 Star：https://github.com/anthonyhann/christmas-tree

DONE

log "启动开发服务器"
exec npx vite --port "$PORT" --strictPort
