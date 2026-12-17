$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

function Stop-WithMessage([string]$Message) {
    Write-Host ""
    Write-Host $Message -ForegroundColor Red
    Write-Host ""
    exit 1
}

Write-Host "=============================================="
Write-Host " Dev Pipeline V1.0.0 - GitHub 一键上传"
Write-Host " 兼容已存在 LICENSE 的远程仓库"
Write-Host "=============================================="
Write-Host ""

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Stop-WithMessage "未检测到 Git。请先安装：https://git-scm.com/downloads，然后重新运行本脚本。"
}

if (Test-Path (Join-Path $PSScriptRoot ".git")) {
    Stop-WithMessage "当前目录已经存在 .git。为避免影响已有仓库，本脚本停止执行。请使用全新解压目录。"
}

$required = @(
    "README.md",
    "VERSION",
    "zh/.claude/skills/dev-pipeline/SKILL.md",
    "en/.claude/skills/dev-pipeline/SKILL.md"
)
foreach ($item in $required) {
    if (-not (Test-Path (Join-Path $PSScriptRoot $item))) {
        Stop-WithMessage "缺少必要文件：$item。请确认你运行的是完整上传包。"
    }
}

Write-Host "请确认 GitHub 仓库地址。"
Write-Host "如果远程仓库已有 LICENSE，本脚本会先获取远程 main 并尝试安全合并。"
Write-Host ""
$remote = Read-Host "请输入仓库地址（例如 https://github.com/lqskoei/dev-pipeline.git）"

if ($remote -notmatch '^(https://github\.com/[^/\s]+/[^/\s]+(\.git)?|git@github\.com:[^/\s]+/[^/\s]+(\.git)?)$') {
    Stop-WithMessage "仓库地址格式不正确。请使用 GitHub HTTPS 或 SSH 仓库地址。"
}

$confirm = Read-Host "即将上传到：$remote。确认继续吗？(Y/N)"
if ($confirm -notmatch '^(Y|y|YES|yes)$') {
    Write-Host "已取消，没有执行上传。"
    exit 0
}

Write-Host ""
Write-Host "[1/7] 初始化本地 Git 仓库..."
& git init
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "git init 失败。" }

& git branch -M main
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "创建 main 分支失败。" }

# Git 仓库初始化后，才能设置 --local 用户信息。
$userName = (& git config user.name 2>$null)
if ([string]::IsNullOrWhiteSpace(($userName -join ""))) {
    $userName = Read-Host "请输入 Git 提交显示名称"
    if ([string]::IsNullOrWhiteSpace($userName)) {
        Stop-WithMessage "Git 用户名称不能为空。"
    }
    & git config --local user.name $userName
    if ($LASTEXITCODE -ne 0) { Stop-WithMessage "设置 Git 用户名称失败。" }
}

$userEmail = (& git config user.email 2>$null)
if ([string]::IsNullOrWhiteSpace(($userEmail -join ""))) {
    $userEmail = Read-Host "请输入 Git 提交邮箱"
    if ([string]::IsNullOrWhiteSpace($userEmail)) {
        Stop-WithMessage "Git 提交邮箱不能为空。"
    }
    & git config --local user.email $userEmail
    if ($LASTEXITCODE -ne 0) { Stop-WithMessage "设置 Git 用户邮箱失败。" }
}

Write-Host "[2/7] 添加项目文件..."
& git add -A
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "git add 失败。" }

Write-Host "[3/7] 创建 V1.0.0 项目提交..."
& git commit -m "Release Dev Pipeline V1.0.0"
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "git commit 失败。请检查 Git 用户信息和文件状态。" }

Write-Host "[4/7] 关联 GitHub 仓库..."
& git remote add origin $remote
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "添加远程仓库失败。" }

Write-Host "[5/7] 获取远程仓库现有内容..."
& git fetch origin
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "获取远程内容失败。请检查仓库地址、网络和 GitHub 登录权限。" }

& git show-ref --verify --quiet refs/remotes/origin/main
$remoteMainExists = ($LASTEXITCODE -eq 0)
if ($remoteMainExists) {
    Write-Host "检测到远程 main 分支，正在保留远程提交并合并本地项目..."
    & git merge origin/main --allow-unrelated-histories --no-edit
    if ($LASTEXITCODE -ne 0) {
        & git merge --abort *> $null
        Stop-WithMessage "远程与本地文件存在合并冲突，已尝试中止合并。没有强制覆盖远程内容。请联系我处理冲突后再推送。"
    }
} else {
    Write-Host "远程 main 分支不存在，将首次推送本地 main。"
}

Write-Host "[6/7] 创建版本标签..."
& git tag -a v1.0.0 -m "Dev Pipeline V1.0.0"
if ($LASTEXITCODE -ne 0) { Stop-WithMessage "创建 v1.0.0 标签失败。请检查本地是否已有同名标签。" }

Write-Host "[7/7] 推送 main 分支和 v1.0.0 标签..."
& git push -u origin main --follow-tags
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "推送未完成。没有执行强制推送，也没有覆盖远程内容。" -ForegroundColor Yellow
    Write-Host "请检查 GitHub 登录/权限，或将错误信息发给我。"
    exit 1
}

Write-Host ""
Write-Host "源码和 v1.0.0 标签已成功推送到 GitHub。" -ForegroundColor Green
Write-Host ""

$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh) {
    & gh auth status *> $null
    if ($LASTEXITCODE -eq 0) {
        $releaseChoice = Read-Host "是否同时创建 GitHub Release 并上传中英文 ZIP 附件？(Y/N，默认 Y)"
        if ([string]::IsNullOrWhiteSpace($releaseChoice) -or $releaseChoice -match '^(Y|y|YES|yes)$') {
            $bilingual = Join-Path $PSScriptRoot "release-assets/dev-pipeline-v1.0.0-bilingual.zip"
            $zh = Join-Path $PSScriptRoot "release-assets/dev-pipeline-v1.0.0-zh.zip"
            $en = Join-Path $PSScriptRoot "release-assets/dev-pipeline-v1.0.0-en.zip"
            & gh release create v1.0.0 $bilingual $zh $en --title "Dev Pipeline V1.0.0 - Bilingual Edition" --notes "Dev Pipeline V1.0.0. Bilingual Claude Code multi-agent workflow supporting Feature Mode and Debug Mode. Includes Chinese and English skill packages."
            if ($LASTEXITCODE -eq 0) {
                Write-Host "GitHub Release 创建成功，三个 ZIP 附件已上传。" -ForegroundColor Green
            } else {
                Write-Host "源码已上传，但 Release 创建失败。你可以稍后在 GitHub Releases 页面手动创建。" -ForegroundColor Yellow
            }
        } else {
            Write-Host "已跳过 Release 创建。"
        }
    } else {
        Write-Host "检测到 GitHub CLI，但尚未登录。运行 gh auth login 后可创建 Release。" -ForegroundColor Yellow
    }
} else {
    Write-Host "未检测到 GitHub CLI，因此跳过自动 Release。" -ForegroundColor Yellow
    Write-Host "你可以在 GitHub Releases 页面手动创建 v1.0.0 并上传 release-assets 中的三个 ZIP。"
}

Write-Host ""
Write-Host "完成！请打开 GitHub 仓库检查文件。" -ForegroundColor Green
