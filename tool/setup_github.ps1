# 一键把项目推到 GitHub，并可选触发 iOS 云构建
#
# 用法：
#   .\tool\setup_github.ps1                      # 推送（用已配置的 origin）
#   .\tool\setup_github.ps1 -CreateRepo          # 先建仓库再推送
#   .\tool\setup_github.ps1 -TriggerActions      # 推送后触发 iOS 云构建
#
# 前置条件：
#   - 已安装 gh CLI 并完成 `gh auth login`
#   - 仓库地址已配置为 origin

param(
    [switch]$CreateRepo,
    [switch]$TriggerActions,
    [string]$RepoName = 'collection_detail_flutter',
    [string]$Visibility = 'public'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

function Step($msg) { Write-Host "`n>>> $msg" -ForegroundColor Cyan }

# ---------- 检查 gh ----------
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "未找到 gh CLI。请先安装：winget install GitHub.cli" -ForegroundColor Red
    Write-Host "或从 https://github.com/cli/cli/releases 下载 gh_*_windows_amd64.zip 解压后加入 PATH"
    exit 1
}

Step '检查 GitHub 登录状态'
gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n请先登录：gh auth login" -ForegroundColor Yellow
    Write-Host "（选 GitHub.com -> HTTPS -> 浏览器授权）"
    exit 1
}

# ---------- 确保 remote ----------
Step '检查 git remote'
$remote = (git remote -v | Select-Object -First 1)
if (-not $remote) {
    $user = gh api user --jq .login
    $url = "https://github.com/$user/$RepoName.git"
    Write-Host "未配置 remote，添加：$url"
    git remote add origin $url
}
git remote -v

# ---------- 建仓库（可选） ----------
if ($CreateRepo) {
    Step "创建仓库 $RepoName（$Visibility）"
    $exists = gh repo view $RepoName 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "仓库已存在，跳过创建"
    } else {
        gh repo create $RepoName --public --source=. --remote=origin --push
    }
}

# ---------- 推送 ----------
Step '推送代码到 GitHub'
git branch -M main
git add -A
git commit -m "chore: 更新收集详情 App" 2>$null
git push -u origin main

# ---------- 触发云构建（可选） ----------
if ($TriggerActions) {
    Step '触发 iOS 云构建（GitHub Actions）'
    gh workflow run ios-build.yml --ref main
    Write-Host "已触发。查看进度："
    Write-Host "  gh run watch"
    Write-Host "  或打开 https://github.com/$((git remote get-url origin) -replace '.*github.com/','' -replace '\.git$','')/actions"
}

Write-Host "`n完成！" -ForegroundColor Green
