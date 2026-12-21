#!/usr/bin/env bash
# 发版脚本：更新 plugin.json 版本 → 提交 → 打标签 → 推送 → 创建 GitHub Release
# 用法：./scripts/release.sh patch|minor|major|X.Y.Z
set -euo pipefail

cd "$(dirname "$0")/.."

BUMP="${1:-}"
if [[ -z "$BUMP" ]]; then
  echo "用法：./scripts/release.sh patch|minor|major|X.Y.Z" >&2
  exit 1
fi

# 1. 工作区必须干净
if [[ -n "$(git status --porcelain)" ]]; then
  echo "✗ 工作区有未提交的改动，请先 commit 或 stash。" >&2
  git status --short >&2
  exit 1
fi

# 2. 算新版本号
CURRENT=$(node -e "console.log(require('./plugin.json').version)")
NEXT=$(node -e '
  const cur = process.argv[1];
  const arg = process.argv[2];
  const m = cur.match(/^(\d+)\.(\d+)\.(\d+)$/);
  if (!m) { console.error("当前版本号不合法：" + cur); process.exit(1); }
  let [_, a, b, c] = m.map(Number);
  if (/^\d+\.\d+\.\d+$/.test(arg)) { console.log(arg); process.exit(0); }
  if (arg === "major") { a++; b = 0; c = 0; }
  else if (arg === "minor") { b++; c = 0; }
  else if (arg === "patch") { c++; }
  else { console.error("参数必须是 patch / minor / major / X.Y.Z"); process.exit(1); }
  console.log(`${a}.${b}.${c}`);
' "$CURRENT" "$BUMP")

echo "版本：$CURRENT → $NEXT"
if git rev-parse -q --verify "refs/tags/v$NEXT" >/dev/null; then
  echo "✗ 标签 v$NEXT 已存在。" >&2
  exit 1
fi

# 3. 语法检查
node --check xdb-ai/main.js

# 4. 更新 plugin.json 里的 version
node -e '
  const fs = require("fs");
  const p = JSON.parse(fs.readFileSync("plugin.json", "utf8"));
  p.version = process.argv[1];
  fs.writeFileSync("plugin.json", JSON.stringify(p, null, 2) + "\n");
' "$NEXT"

# 5. 提交 + 打标签
git add plugin.json
git commit -m "chore(release): v$NEXT"
git tag -a "v$NEXT" -m "v$NEXT"

# 6. 推送
git push origin HEAD
git push origin "v$NEXT"

# 7. 打包并创建 Release
mkdir -p dist
ZIP="dist/obnotion-v$NEXT.zip"
rm -f "$ZIP"
zip -qr "$ZIP" plugin.json xdb-ai/main.js xdb-ai/styles.css

NOTES=$(awk -v v="$NEXT" '
  $0 ~ "^## \\[" v "\\]" { found=1; next }
  found && /^## \[/ { exit }
  found { print }
' CHANGELOG.md || true)

gh release create "v$NEXT" "$ZIP" \
  --title "v$NEXT" \
  --notes "${NOTES:-Release v$NEXT}"

echo "✓ 已发布 v$NEXT：$(gh release view "v$NEXT" --json url -q .url)"
