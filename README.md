# PCL2 隐藏主题解锁工具

**版本 1.0.0** · 2026-12-01 · 适用于 PCL2 正式版

PCL2 的隐藏主题默认锁着。这个工具只改注册表里的解锁串，不动 PCL 程序文件。

思路来自 [zero-delimiter/PCLThemeUnlocker](https://github.com/zero-delimiter/PCLThemeUnlocker)。原版是 C++，这里是 C# 重写，并附编译好的 exe。

## 用法

1. 下载 [`dist/PCLThemeUnlocker.exe`](dist/PCLThemeUnlocker.exe)，或去 [Releases](https://github.com/Change-phon/PCL2-Theme-Unlocker/releases)
2. 完全退出 PCL2，托盘图标也要退
3. 运行工具
4. 打开 PCL2 →「设置 → 个性化 → 主题」

解锁串和本机绑定，换电脑要重跑。原注册表值会备份到 `%APPDATA%\PCLThemeUnlocker\`。

## 命令行

```powershell
irm https://raw.githubusercontent.com/Change-phon/PCL2-Theme-Unlocker/main/quickstart.ps1 | iex
```

raw 被墙就用 jsDelivr：

```powershell
irm https://cdn.jsdelivr.net/gh/Change-phon/PCL2-Theme-Unlocker@main/quickstart.ps1 | iex
```

手动编译：

```powershell
git clone --depth 1 https://github.com/Change-phon/PCL2-Theme-Unlocker.git
cd PCL2-Theme-Unlocker
powershell -ExecutionPolicy Bypass -File .\build.ps1
.\dist\PCLThemeUnlocker.exe
```

## 参数

| 参数 | 说明 |
| --- | --- |
| 无 | 解锁全部主题 |
| `-n` / `--dry-run` | 只显示，不写注册表 |
| `--max=N` | 解锁 `0..N`，默认 `14` |
| `-h` / `--help` | 帮助 |

## 改了什么

只改 `HKCU\Software\PCL\UiLauncherThemeHide2`。值是加密后的主题序号，和本机识别码绑定。工具不联网。

## 恢复

每次运行都会备份原值为 `.reg`，路径会打印出来，双击导入即可。

也可以直接删掉 `UiLauncherThemeHide2`，让 PCL2 重新计算。

## 没生效

- 确认 PCL2 完全退出，包括托盘
- 确认运行工具和 PCL2 是同一个 Windows 账户
- 用 `--dry-run` 对比识别码
- 12～14 号主题可能还校验 `UiLauncherThemeGold`，可以带 `PCL\Log.txt` 提 Issue

工具会写注册表，个别杀软可能误报。源码在 [`src/PCLThemeUnlocker.cs`](src/PCLThemeUnlocker.cs)。

隐藏主题是 PCL2 的彩蛋/赞助内容，喜欢请支持原作者龙腾猫跃。

## 截图

![PCL2 主题页](docs/theme.png)

![工具输出](docs/run.png)

[Unlicense](LICENSE)
