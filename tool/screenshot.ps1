param(
    [int]$Port = 8899,
    [string]$OutDir = "$env:TEMP\collection_detail_shots",
    [int]$Width = 520,
    [int]$Height = 1500
)

# 用法（先 flutter build web，再运行本脚本）：
#   .\tool\screenshot.ps1
# 会在 $OutDir 生成界面截图，供无 iOS 设备时核对 UI。

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$webDir = Join-Path $projectRoot 'build\web'

if (-not (Test-Path (Join-Path $webDir 'index.html'))) {
    Write-Host '未找到 build\web，请先执行：flutter build web' -ForegroundColor Yellow
    exit 1
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# 启动静态服务器
$server = Start-Process -FilePath 'python' `
    -ArgumentList '-m', 'http.server', $Port, '--bind', '127.0.0.1' `
    -WorkingDirectory $webDir -NoNewWindow -PassThru
Start-Sleep -Seconds 3

try {
    $chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
    if (-not (Test-Path $chrome)) {
        $chrome = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
    }
    if (-not (Test-Path $chrome)) {
        Write-Host '未找到 Chrome / Edge' -ForegroundColor Red
        exit 1
    }

    $shot = Join-Path $OutDir 'detail.png'
    $profile = Join-Path $env:TEMP 'screenshot_chrome_profile'
    if (Test-Path $profile) { Remove-Item $profile -Recurse -Force }

    & $chrome --headless=new --disable-gpu --no-sandbox `
        --user-data-dir="$profile" --hide-scrollbars `
        --window-size=$Width,$Height --virtual-time-budget=20000 `
        --screenshot="$shot" "http://127.0.0.1:$Port/index.html" 2>&1 | Out-Null

    if (Test-Path $shot) {
        Write-Host "截图已生成：$shot" -ForegroundColor Green
    } else {
        Write-Host '截图失败' -ForegroundColor Red
    }
} finally {
    Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue
}
