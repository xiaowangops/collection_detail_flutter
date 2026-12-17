param(
    [string]$Repo = 'xiaowangops/collection_detail_flutter',
    [int]$TimeoutMin = 60,
    # 只关注该提交（分支 HEAD）触发的构建，忽略更早的失败任务
    [string]$Ref = ''
)

# 后台盯着 iOS 云构建，完成后自动下载产物到本地。
# 用法：.\tool\watch_ios_build.ps1

$ErrorActionPreference = 'Continue'
$gh = "$env:LOCALAPPDATA\Programs\GitHub CLI\bin\gh.exe"
if (-not (Test-Path $gh)) { Write-Host '未找到 gh' -ForegroundColor Red; exit 1 }

if (-not $Ref) {
    $Ref = (& gh api "repos/$Repo/commits/master" --jq '.sha' 2>$null | Select-Object -First 1)
}
if (-not $Ref) { Write-Host '无法确定目标提交' -ForegroundColor Red; exit 1 }
Write-Host "关注提交：$Ref" -ForegroundColor Cyan

$downloadDir = Join-Path $env:USERPROFILE 'Downloads\ios_build'
New-Item -ItemType Directory -Force -Path $downloadDir | Out-Null

$deadline = (Get-Date).AddMinutes($TimeoutMin)
$lastStatus = ''

while ((Get-Date) -lt $deadline) {
    $runs = & $gh run list --repo $Repo --limit 10 --json status,conclusion,workflowName,url,databaseId,headSha 2>$null |
            ConvertFrom-Json
    if (-not $runs) { Start-Sleep -Seconds 20; continue }

    # 只处理当前提交的构建
    $mine = @($runs | Where-Object { $_.headSha -eq $Ref })
    if ($mine.Count -eq 0) { Start-Sleep -Seconds 20; continue }

    foreach ($run in $mine) {
        $label = "$($run.workflowName) [$($run.databaseId)]"
        $state = "$($run.status)/$($run.conclusion)"
        if ("$label $state" -ne $lastStatus) {
            Write-Host ("[{0:HH:mm:ss}] {1} -> {2}" -f (Get-Date), $label, $state)
            $lastStatus = "$label $state"
        }

        if ($run.status -eq 'completed') {
            if ($run.conclusion -eq 'success') {
                Write-Host "`n构建成功，下载产物..." -ForegroundColor Green
                & $gh run download $run.databaseId --repo $Repo --dir $downloadDir 2>&1 | Out-Null
                Write-Host "产物目录：$downloadDir" -ForegroundColor Green
                Get-ChildItem $downloadDir -Recurse | Select-Object FullName, Length
                exit 0
            } elseif ($run.conclusion -eq 'cancelled') {
                # 被取消的旧任务，忽略
                continue
            } else {
                Write-Host "`n构建失败 ($($run.conclusion))，输出日志：" -ForegroundColor Red
                & $gh run view $run.databaseId --repo $Repo --log-failed 2>&1 | Select-Object -Last 40
                exit 1
            }
        }
    }
    Start-Sleep -Seconds 20
}

Write-Host "等待超时（$TimeoutMin 分钟）" -ForegroundColor Yellow
exit 2
