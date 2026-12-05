# PCL2 隐藏主题解锁工具

**版本 1.0.0** · 2026-12-01 · 适用于 PCL2 正式版

PCL2 的隐藏主题默认锁着。这个小工具改一下注册表，把主题列表解锁，不碰 PCL 的程序文件。

思路来自 [zero-delimiter/PCLThemeUnlocker](https://github.com/zero-delimiter/PCLThemeUnlocker)。原版只有 C++ 源码，这里是 C# 重写，并直接提供编译好的 exe。

## 截图

解锁后的 PCL2 主题页：

![PCL2 主题页](docs/theme.png)

工具运行输出（识别码和密钥已打码；如果当前已经解锁，会提示无需重复操作）：

![工具输出](docs/run.png)

## 用法

1. 下载 [`dist/PCLThemeUnlocker.exe`](dist/PCLThemeUnlocker.exe)，或去 [Releases](https://github.com/Change-phon/PCL2-Theme-Unlocker/releases) 下
2. 完全退出 PCL2，托盘图标也要退
3. 双击运行
4. 重新打开 PCL2 →「设置 → 个性化 → 主题」

解锁串和本机识别码绑定，换电脑要重新跑。工具会先备份原注册表值，路径在运行结束时打印出来，默认在：

```
%APPDATA%\PCLThemeUnlocker\
```

## 不想下载 exe

在 PowerShell 里跑这一行，会自动拉源码、编译、运行：

```powershell
irm https://raw.githubusercontent.com/Change-phon/PCL2-Theme-Unlocker/main/quickstart.ps1 | iex
```

国内拉不动 raw 的话换 jsDelivr：

```powershell
irm https://cdn.jsdelivr.net/gh/Change-phon/PCL2-Theme-Unlocker@main/quickstart.ps1 | iex
```

jsDelivr 不返回 charset，中文可能显示成乱码，功能不受影响。脚本里的 `git clone` 也会按 github.com → ghproxy.net → gitclone.com → zip 的顺序回退。

手动编译：

```powershell
git clone --depth 1 https://github.com/Change-phon/PCL2-Theme-Unlocker.git
cd PCL2-Theme-Unlocker
powershell -ExecutionPolicy Bypass -File .\build.ps1
.\dist\PCLThemeUnlocker.exe
```

只用 Windows 自带的 .NET Framework 编译器，不用装 Visual Studio 或 SDK。没装 git 也没关系，`quickstart.ps1` 会改用 zip 下载源码。

## 参数

| 参数 | 说明 |
| --- | --- |
| 无 | 解锁全部主题 |
| `-n` / `--dry-run` | 只打印识别码和解锁串，不写注册表 |
| `--max=N` | 解锁 `0..N` 号主题，默认 `14` |
| `-h` / `--help` | 帮助 |

## 改了什么

只改这一项：

```
HKCU\Software\PCL\UiLauncherThemeHide2
```

值是 DES-CBC 加密后再 Base64 的字符串，密钥由本机识别码派生，所以不是通用的注册表文件。工具不联网，也不上传数据。

## 恢复

每次运行都会备份成 `.reg`，路径会打印出来。双击导入即可还原。

也可以直接删掉 `UiLauncherThemeHide2`，让 PCL2 重新按原来的逻辑计算。

## 没生效

- 确认 PCL2 已经完全退出，包括托盘
- 确认运行工具和运行 PCL2 是同一个 Windows 账户
- 用 `--dry-run` 对一下识别码和 PCL2 里显示的是否一致
- 12～14 号主题可能还会校验 `UiLauncherThemeGold`，可以带 `PCL\Log.txt` 提 Issue

工具会写注册表，个别杀软可能误报。源码在 [`src/PCLThemeUnlocker.cs`](src/PCLThemeUnlocker.cs)，可以自己用 `build.ps1` 编一个。

隐藏主题是 PCL2 的彩蛋/赞助内容，喜欢的话请支持原作者龙腾猫跃。

[Unlicense](LICENSE)
