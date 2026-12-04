<#
  PCL2 隐藏主题解锁 —— 从源码一键运行

  用法（PowerShell）：
      irm https://raw.githubusercontent.com/Change-phon/PCL2-Theme-Unlocker/main/quickstart.ps1 | iex

  或者本地：
      powershell -ExecutionPolicy Bypass -File .\quickstart.ps1

  流程：获取源码 -> 用本机 .NET Framework 编译器编译 -> 运行。
  不下载任何预编译二进制，全部在你自己的电脑上编译出来。
#>

# 注意：这里刻意用 Continue。PowerShell 5.1 会把原生程序写到 stderr 的
# 正常进度信息（比如 git clone 的 "Cloning into..."）包装成 ErrorRecord，
# 在 Stop 模式下会被当成终止错误抛出。所有失败都靠 $LASTEXITCODE / 路径检查判断。
$ErrorActionPreference = 'Continue'

$RepoUrl = 'https://github.com/Change-phon/PCL2-Theme-Unlocker.git'
$ZipUrl  = 'https://codeload.github.com/Change-phon/PCL2-Theme-Unlocker/zip/refs/heads/main'
$WorkDir = Join-Path $env:TEMP 'PCL2-Theme-Unlocker'

function Step([string]$Text) {
    Write-Host ''
    Write-Host "==> $Text" -ForegroundColor Cyan
}

# ---------- 1. 获取源码 ----------
Step '1/3 获取源码'

if (Get-Command git -ErrorAction SilentlyContinue) {
    if (Test-Path (Join-Path $WorkDir '.git')) {
        Write-Host "    更新已有仓库: $WorkDir" -ForegroundColor DarkGray
        git -C $WorkDir fetch --depth 1 origin main 2>&1 | Out-Null
        git -C $WorkDir reset --hard origin/main 2>&1 | Out-Null
    } else {
        Write-Host "    git clone -> $WorkDir" -ForegroundColor DarkGray
        if (Test-Path $WorkDir) { Remove-Item $WorkDir -Recurse -Force }
        git clone --depth 1 $RepoUrl $WorkDir 2>&1 | Out-Null
    }
} else {
    Write-Host '    未检测到 git，改用 zip 下载' -ForegroundColor DarkGray
    $tmp = Join-Path $env:TEMP ('pcltu-' + [guid]::NewGuid().ToString('N') + '.zip')
    try {
        Invoke-WebRequest -Uri $ZipUrl -OutFile $tmp -UseBasicParsing -ErrorAction Stop
        if (Test-Path $WorkDir) { Remove-Item $WorkDir -Recurse -Force }
        Expand-Archive -Path $tmp -DestinationPath $WorkDir -Force -ErrorAction Stop
    } catch {
        Write-Host "    下载失败: $($_.Exception.Message)" -ForegroundColor Red
    return
    } finally {
        Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    }

    $inner = Get-ChildItem -Path $WorkDir -Directory | Select-Object -First 1
    if ($inner) {
        Get-ChildItem -Path $inner.FullName -Force | Move-Item -Destination $WorkDir -Force
        Remove-Item $inner.FullName -Recurse -Force
    }
}

if (-not (Test-Path (Join-Path $WorkDir 'src\PCLThemeUnlocker.cs'))) {
    Write-Host '    获取源码失败：检查网络，或把 $RepoUrl 换成镜像地址后重试' -ForegroundColor Red
    return
}
Write-Host '    源码就绪' -ForegroundColor DarkGray

# ---------- 2. 编译 ----------
Step '2/3 本机编译（无需 Visual Studio）'
& (Join-Path $WorkDir 'build.ps1')
if (-not (Test-Path (Join-Path $WorkDir 'dist\PCLThemeUnlocker.exe'))) {
    Write-Host '    编译失败' -ForegroundColor Red
    return
}

# ---------- 3. 运行 ----------
Step '3/3 运行'
& (Join-Path $WorkDir 'dist\PCLThemeUnlocker.exe')
