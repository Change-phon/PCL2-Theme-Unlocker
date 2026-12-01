<#
  构建 PCLThemeUnlocker.exe
  依赖：Windows 自带的 .NET Framework 4.x 编译器（csc.exe），无需安装 Visual Studio。
#>
$ErrorActionPreference = 'Stop'

$root   = $PSScriptRoot
$src    = Join-Path $root 'src\PCLThemeUnlocker.cs'
$dist   = Join-Path $root 'dist'
$out    = Join-Path $dist 'PCLThemeUnlocker.exe'

$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) {
    $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
}
if (-not (Test-Path $csc)) {
    throw '未找到 csc.exe，请确认已安装 .NET Framework 4.x'
}

New-Item -ItemType Directory -Path $dist -Force | Out-Null

& $csc /nologo /target:exe /platform:anycpu /optimize+ /codepage:65001 `
    /r:System.dll "/out:$out" "$src"

if ($LASTEXITCODE -ne 0) { throw "编译失败，退出码 $LASTEXITCODE" }

$size = [math]::Round((Get-Item $out).Length / 1KB, 1)
Write-Host ""
Write-Host "编译成功: $out ($size KB)" -ForegroundColor Green
