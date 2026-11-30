# 上音 App 样本采集包导出脚本
# 用法：
#   powershell -ExecutionPolicy Bypass -File pull_samples.ps1
#   powershell -ExecutionPolicy Bypass -File pull_samples.ps1 -Serial <设备序列号> -Dest D:\samples_out
#   powershell -ExecutionPolicy Bypass -File pull_samples.ps1 -Session session_20261130_142913
param(
    [string]$Serial = "",
    [string]$Dest = "",
    [string]$Session = "",
    [string]$Package = "com.shangyin.auto"
)

$ErrorActionPreference = "Stop"
$remoteRoot = "/sdcard/Android/data/$Package/files/samples"

function Find-Adb {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"),
        "C:\Android\Sdk\platform-tools\adb.exe",
        (Join-Path $env:USERPROFILE "AppData\Local\Android\Sdk\platform-tools\adb.exe")
    )
    foreach ($c in $candidates) { if (Test-Path $c) { return $c } }
    throw "未找到 adb，请安装 Android SDK platform-tools 或把 adb 加入 PATH。"
}

$adb = Find-Adb
$adbArgs = @()
if ($Serial -ne "") { $adbArgs += @("-s", $Serial) }

Write-Host "adb: $adb"
& $adb @adbArgs devices

if ($Session -eq "") {
    Write-Host "`n远端会话目录："
    $list = & $adb @adbArgs shell "ls $remoteRoot" 2>$null
    if (-not $list) { throw "远端不存在采集目录 $remoteRoot（先在上音 App 里打开「样本采集」跑一次）。" }
    $sessions = ($list -split "`r?`n") | Where-Object { $_ -match "^session_" } | Sort-Object
    $sessions | ForEach-Object { Write-Host "  $_" }
    if ($sessions.Count -eq 0) { throw "没有找到 session_* 目录。" }
    $Session = $sessions[-1]
    Write-Host "`n默认取最新会话：$Session"
}

if ($Dest -eq "") {
    $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $Dest = Join-Path (Get-Location) "pulled\$stamp"
}
New-Item -ItemType Directory -Force -Path $Dest | Out-Null

$remote = "$remoteRoot/$Session"
Write-Host "`n拉取 $remote -> $Dest"
& $adb @adbArgs pull $remote $Dest

$local = Join-Path $Dest $Session
$events = Join-Path $local "events.jsonl"
$shots = Join-Path $local "shots"

$eventCount = 0
if (Test-Path $events) { $eventCount = (Get-Content $events | Where-Object { $_.Trim() -ne "" }).Count }
$shotCount = 0
if (Test-Path $shots) { $shotCount = (Get-ChildItem $shots -File).Count }

Write-Host "`n完成："
Write-Host "  会话目录：$local"
Write-Host "  事件条数：$eventCount"
Write-Host "  截图张数：$shotCount"
Write-Host "`n提交到样本仓库时请先复查：events.jsonl / manifest.md 是否含账号、手机号等敏感信息（采集器已脱敏，仍建议人工确认）。"
