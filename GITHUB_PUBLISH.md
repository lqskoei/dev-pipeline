# GitHub 一键上传说明（Dev Pipeline V1.0.0｜脚本修正版）

此上传包已适配 `https://github.com/lqskoei/dev-pipeline` 这类已经初始化、包含 LICENSE 提交的仓库。

## 你需要准备

- 一个 GitHub 账号。
- 本机安装 Git：https://git-scm.com/downloads
- 已创建 GitHub 仓库。你的仓库地址是：
  `https://github.com/lqskoei/dev-pipeline.git`

## Windows

1. 下载并解压完整上传工具包。
2. 双击 `一键上传到GitHub.bat`。
3. 在提示时输入：
   `https://github.com/lqskoei/dev-pipeline.git`
4. 输入 `Y` 确认。
5. 等待上传结束。

## macOS

1. 解压完整上传工具包。
2. 双击 `一键上传到GitHub.command`。
3. 如系统阻止运行，可在终端进入解压目录后执行：
   `bash upload-to-github.sh`
4. 输入仓库地址并确认。

## Linux

在解压目录运行：

```bash
bash upload-to-github.sh
```

## 脚本会做什么

- 初始化本地 Git 仓库并创建 `main` 分支。
- 添加项目文件并提交 `Release Dev Pipeline V1.0.0`。
- 关联你提供的 GitHub 仓库。
- 获取远程已有提交。
- 如果远程存在 `main`，尝试通过 `--allow-unrelated-histories` 合并本地和远程历史，保留远程已有的 LICENSE。
- 创建 `v1.0.0` 标签。
- 推送 `main` 和标签。
- 如果安装并登录 GitHub CLI（`gh`），可选择创建 GitHub Release 并上传三个 ZIP 包。

## 重要安全行为

- 不执行 `git push --force`。
- 如果本地目录已经有 `.git`，脚本停止，避免覆盖或污染已有仓库。
- 如果远程与本地存在同名文件冲突，脚本会中止合并并停止，不会覆盖远程内容。
- 如果 GitHub 认证失败或推送被拒绝，脚本停止并保留错误信息。
- 不会自动部署或发布到生产环境。

## 认证

HTTPS 推送时按 Git Credential Manager / 浏览器的提示完成 GitHub 登录。不要把密码或 Personal Access Token 写入脚本或仓库。也可以使用已配置 SSH Key 的地址。

## 后续更新

此脚本用于首次发布。首次上传完成后，不要重复运行首次上传脚本。后续更新请在项目目录使用常规 Git 工作流：`git add`、`git commit`、`git push`，并按需创建新的版本标签。


## 脚本修正说明

此修正版已调整 Git 身份配置顺序：先执行 `git init`，再使用 `git config --local` 设置提交名称和邮箱，避免在仓库初始化前出现 `--local can only be used inside a git repository`。
