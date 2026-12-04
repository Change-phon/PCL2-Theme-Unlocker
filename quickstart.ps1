<#
  PCL2 隐藏主题解锁 —— 从源码一键运行

  用法（PowerShell）：
      irm https://raw.githubusercontent.com/Change-phon/PCL2-Theme-Unlocker/main/quickstart.ps1 | iex

  国内网络拉不到上面这个地址时，改用 jsDelivr 镜像：
      irm https://cdn.jsdelivr.net/gh/Change-phon/PCL2-Theme-Unlocker@main/quickstart.ps1 | iex

  或者本地：
      powershell -ExecutionPolicy Bypass -File .\quickstart.ps1

  流程：获取源码 -> 用本机 .NET Framework 编译器编译 -> 运行。
  不下载任何预编译二进制，全部在你自己的电脑上编译出来。
#>

# 注意：这里刻意用 Continue。PowerShell 5.1 会把原生程序写到 stderr 的
# 正常进度信息（比如 git clone 的 "Cloning into..."）包装成 ErrorRecord，
# 在 Stop 模式下会被当成终止错误抛出。所有失败都靠 $LASTEXITCODE / 路径检查判断。
$ErrorActionPreference = 'Continue'

$WorkDir = Join-Path $env:TEMP 'PCL2-Theme-Unlocker'
$SourceFile = Join-Path $WorkDir 'src\PCLThemeUnlocker.cs'

# 依次尝试的源码地址，前面的不通就换下一个
$GitMirrors = @(
    'https://github.com/Change-phon/PCL2-Theme-Unlocker.git',
    'https://ghproxy.net/https://github.com/Change-phon/PCL2-Theme-Unlocker.git',
    'https://gitclone.com/github.com/Change-phon/PCL2-Theme-Unlocker.git'
)
$ZipMirrors = @(
    'https://codeload.github.com/Change-phon/PCL2-Theme-Unlocker/zip/refs/heads/main',
    'https://ghproxy.net/https://github.com/Change-phon/PCL2-Theme-Unlocker/archive/refs/heads/main.zip'
)

function Step([string]$Text) {
    Write-Host ''
    Write-Host "==> $Text" -ForegroundColor Cyan
}

function New-CleanDir {
    if (Test-Path $WorkDir) { Remove-Item $WorkDir -Recurse -Force -ErrorAction SilentlyContinue }
}

# ---------- 1. 获取源码 ----------
Step '1/3 获取源码'

$hasGit = [bool](Get-Command git -ErrorAction SilentlyContinue)
$ok = $false

if ($hasGit) {
    # 已经 clone 过就先尝试增量更新
    if (Test-Path (Join-Path $WorkDir '.git')) {
        Write-Host "    更新已有仓库: $WorkDir" -ForegroundColor DarkGray
        git -C $WorkDir fetch --depth 1 origin main 2>&1 | Out-Null
        git -C $WorkDir reset --hard origin/main 2>&1 | Out-Null
        if (Test-Path $SourceFile) { $ok = $true }
    }

    if (-not $ok) {
        foreach ($url in $GitMirrors) {
            Write-Host "    git clone $url" -ForegroundColor DarkGray
            New-CleanDir
            git clone --depth 1 $url $WorkDir 2>&1 | Out-Null
            if (Test-Path $SourceFile) { $ok = $true; break }
            Write-Host '    失败，换下一个镜像...' -ForegroundColor Yellow
        }
    }
}

# 没有 git 或所有镜像都失败：退化为下载 zip
if (-not $ok) {
    foreach ($url in $ZipMirrors) {
        Write-Host "    下载 zip $url" -ForegroundColor DarkGray
        $tmp = Join-Path $env:TEMP ('pcltu-' + [guid]::NewGuid().ToString('N') + '.zip')
        try {
            Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing -ErrorAction Stop
            New-CleanDir
            Expand-Archive -Path $tmp -DestinationPath $WorkDir -Force -ErrorAction Stop

            $inner = Get-ChildItem -Path $WorkDir -Directory | Select-Object -First 1
            if ($inner) {
                Get-ChildItem -Path $inner.FullName -Force | Move-Item -Destination $WorkDir -Force
                Remove-Item $inner.FullName -Recurse -Force
            }
            if (Test-Path $SourceFile) { $ok = $true }
        } catch {
            Write-Host "    失败: $($_.Exception.Message)" -ForegroundColor Yellow
        } finally {
            Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        }
        if ($ok) { break }
    }
}

if (-not $ok) {
    Write-Host ''
    Write-Host '获取源码失败。可以：' -ForegroundColor Red
    Write-Host '  1. 检查网络 / 代理'
    Write-Host '  2. 手动 git clone 后，在仓库目录里跑 .\build.ps1'
    return
}
Write-Host '    源码就绪' -ForegroundColor DarkGray

# ---------- 2. 编译 ----------
Step '2/3 本机编译（无需 Visual Studio）'
& (Join-Path $WorkDir 'build.ps1')

$exe = Join-Path $WorkDir 'dist\PCLThemeUnlocker.exe'
if (-not (Test-Path $exe)) {
    Write-Host '    编译失败' -ForegroundColor Red
    return
}

# ---------- 3. 运行 ----------
Step '3/3 运行'
& $exe
