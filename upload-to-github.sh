#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

fail() {
  echo
  echo "错误：$1" >&2
  echo
  exit 1
}

echo "=============================================="
echo " Dev Pipeline V1.0.0 - GitHub 一键上传"
echo " 兼容已存在 LICENSE 的远程仓库"
echo "=============================================="
echo

command -v git >/dev/null 2>&1 || fail "未检测到 Git。请先安装：https://git-scm.com/downloads"
[[ ! -e .git ]] || fail "当前目录已经存在 .git。为避免影响已有仓库，本脚本停止执行。请使用全新解压目录。"

for item in README.md VERSION zh/.claude/skills/dev-pipeline/SKILL.md en/.claude/skills/dev-pipeline/SKILL.md; do
  [[ -f "$item" ]] || fail "缺少必要文件：$item。请确认这是完整上传包。"
done

echo "如果远程仓库已有 LICENSE，本脚本会先获取远程 main 并尝试安全合并。"
echo
read -r -p "请输入仓库地址（例如 https://github.com/lqskoei/dev-pipeline.git）： " REMOTE

if [[ ! "$REMOTE" =~ ^https://github\.com/[^/[:space:]]+/[^/[:space:]]+(\.git)?$ && ! "$REMOTE" =~ ^git@github\.com:[^/[:space:]]+/[^/[:space:]]+(\.git)?$ ]]; then
  fail "仓库地址格式不正确。请使用 GitHub HTTPS 或 SSH 仓库地址。"
fi

echo
read -r -p "即将上传到：$REMOTE。确认继续吗？(Y/N) " CONFIRM
[[ "$CONFIRM" =~ ^([Yy]|[Yy][Ee][Ss])$ ]] || { echo "已取消，没有执行上传。"; exit 0; }

echo
echo "[1/7] 初始化本地 Git 仓库..."
git init
git branch -M main

# The repository must exist before setting repository-local Git identity.
if [[ -z "$(git config user.name || true)" ]]; then
  read -r -p "请输入 Git 提交显示名称： " GIT_NAME
  [[ -n "$GIT_NAME" ]] || fail "Git 用户名称不能为空。"
  git config --local user.name "$GIT_NAME"
fi

if [[ -z "$(git config user.email || true)" ]]; then
  read -r -p "请输入 Git 提交邮箱： " GIT_EMAIL
  [[ -n "$GIT_EMAIL" ]] || fail "Git 提交邮箱不能为空。"
  git config --local user.email "$GIT_EMAIL"
fi

echo "[2/7] 添加项目文件..."
git add -A

echo "[3/7] 创建 V1.0.0 项目提交..."
git commit -m "Release Dev Pipeline V1.0.0"

echo "[4/7] 关联 GitHub 仓库..."
git remote add origin "$REMOTE"

echo "[5/7] 获取远程仓库现有内容..."
git fetch origin

if git show-ref --verify --quiet refs/remotes/origin/main; then
  echo "检测到远程 main 分支，正在保留远程提交并合并本地项目..."
  if ! git merge origin/main --allow-unrelated-histories --no-edit; then
    git merge --abort >/dev/null 2>&1 || true
    fail "远程与本地文件存在合并冲突，已尝试中止合并。没有强制覆盖远程内容。请将错误信息发给我处理。"
  fi
else
  echo "远程 main 分支不存在，将首次推送本地 main。"
fi

echo "[6/7] 创建版本标签..."
git tag -a v1.0.0 -m "Dev Pipeline V1.0.0"

echo "[7/7] 推送 main 分支和 v1.0.0 标签..."
if ! git push -u origin main --follow-tags; then
  echo
  echo "推送未完成。没有执行强制推送，也没有覆盖远程内容。" >&2
  echo "请检查 GitHub 登录/权限，或将错误信息发给我。" >&2
  exit 1
fi

echo
echo "源码和 v1.0.0 标签已成功推送到 GitHub。"
echo

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  read -r -p "是否同时创建 GitHub Release 并上传中英文 ZIP 附件？(Y/N，默认 Y) " RELEASE_CHOICE
  if [[ -z "$RELEASE_CHOICE" || "$RELEASE_CHOICE" =~ ^([Yy]|[Yy][Ee][Ss])$ ]]; then
    if gh release create v1.0.0 \
      "release-assets/dev-pipeline-v1.0.0-bilingual.zip" \
      "release-assets/dev-pipeline-v1.0.0-zh.zip" \
      "release-assets/dev-pipeline-v1.0.0-en.zip" \
      --title "Dev Pipeline V1.0.0 - Bilingual Edition" \
      --notes "Dev Pipeline V1.0.0. Bilingual Claude Code multi-agent workflow supporting Feature Mode and Debug Mode. Includes Chinese and English skill packages."; then
      echo "GitHub Release 创建成功，三个 ZIP 附件已上传。"
    else
      echo "源码已上传，但 Release 创建失败。你可以稍后在 GitHub Releases 页面手动创建。"
    fi
  else
    echo "已跳过 Release 创建。"
  fi
else
  echo "未检测到已登录的 GitHub CLI，因此跳过自动 Release。"
  echo "你可以在 GitHub Releases 页面手动创建 v1.0.0，并上传 release-assets 中的三个 ZIP。"
fi

echo
echo "完成！请打开 GitHub 仓库检查文件。"
