# PCL2 隐藏主题解锁

[![build](https://github.com/Change-phon/PCL2-Theme-Unlocker/actions/workflows/build.yml/badge.svg)](https://github.com/Change-phon/PCL2-Theme-Unlocker/actions/workflows/build.yml)
[![License: Unlicense](https://img.shields.io/badge/license-Unlicense-blue.svg)](LICENSE)

一键解锁 **PCL2（Plain Craft Launcher 2）** 的隐藏主题，改完即用，无需重装、无需注入、不碰 PCL 主程序。

> 本工具是 [zero-delimiter/PCLThemeUnlocker](https://github.com/zero-delimiter/PCLThemeUnlocker) 的重实现：
> 原仓库只提供 C++ 源码，本项目把它移植为 C# 并直接提供编译好的可执行文件。

## 直接使用

1. 下载 [`dist/PCLThemeUnlocker.exe`](dist/PCLThemeUnlocker.exe)（或在 [Releases](../../releases) 里下载）
2. **完全退出 PCL2**（任务管理器里确认没有残留进程）
3. 双击运行，看到「解锁完成」即可
4. 重新打开 PCL2 →「设置 → 个性化 → 主题」

运行效果：

```
========================================
  PCL2 隐藏主题解锁工具  v1.0.0
========================================
识别码  : 1234-5678-9ABC-DEF0
当前状态: 0|1|2|3|4|5|6|7|8|9|10|11|12|13|7  (15 个主题)
解锁目标: 0|1|2|3|4|5|6|7|8|9|10|11|12|13|14  (15 个主题)
解锁密钥: XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX=

已备份原值: C:\Users\你\AppData\Roaming\PCLThemeUnlocker\PCL-theme-backup-20261201-104000.reg
解锁完成，共 15 个主题。
请完全退出 PCL2 再重新打开，然后到「设置 → 个性化 → 主题」查看。
```

## 不想下载 exe？直接跑源码

全部代码在你自己的电脑上编译，不下载任何预编译二进制。

**一行命令**（PowerShell 里粘贴即可，自动 clone → 编译 → 运行）：

```powershell
irm https://raw.githubusercontent.com/Change-phon/PCL2-Theme-Unlocker/main/quickstart.ps1 | iex
```

raw.githubusercontent.com 在大陆经常被墙，拉不动就换 jsDelivr 镜像：

```powershell
irm https://cdn.jsdelivr.net/gh/Change-phon/PCL2-Theme-Unlocker@main/quickstart.ps1 | iex
```

> jsDelivr 不返回 charset，PowerShell 可能把脚本里的中文显示成乱码，**功能不受影响**。

脚本内部对 `git clone` 也做了镜像回退（github.com → ghproxy.net → gitclone.com → zip），
全部失败才会报错，不会卡在半路。

**或者手动三步**：

```powershell
git clone --depth 1 https://github.com/Change-phon/PCL2-Theme-Unlocker.git
cd PCL2-Theme-Unlocker
powershell -ExecutionPolicy Bypass -File .\build.ps1
.\dist\PCLThemeUnlocker.exe
```

编译只用 Windows 自带的 .NET Framework 编译器
（`%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe`），**不需要装 Visual Studio 或任何 SDK**。
没装 git 也没关系，`quickstart.ps1` 会自动改用 zip 下载源码。

## 命令行选项

| 参数 | 说明 |
| --- | --- |
| （无） | 解锁全部主题 |
| `-n` / `--dry-run` | 只显示识别码和解锁密钥，不写注册表 |
| `--max=N` | 解锁 `0..N` 号主题，默认 14（共 15 个） |
| `-h` / `--help` | 帮助 |

## 原理

PCL2 把「已解锁的隐藏主题序号」存在注册表里：

```
HKCU\Software\PCL\UiLauncherThemeHide2
```

值是 **DES-CBC 加密 + Base64** 的字符串，密钥由本机识别码派生：

1. 取 `HKLM\SYSTEM\HardwareConfig\LastConfig` 去掉花括号、转大写
2. 拼接 `HKCU\Software\PCL\Identify`，做一次 DJB2 变体异或哈希（64 位回绕）
3. 哈希转 16 位大写十六进制，按 `4-4-4-4` 重排得到识别码，如 `9CE7-1AB3-73F1-55FA`
4. `DES key = ("PCL" + 识别码)` 的同一个哈希的十进制前 8 位，IV 固定 `95168702`
5. 明文 `0|1|2|...|14` 加密后写入

所以解锁串是**一机一码**的，换台电脑需要重新生成。

## 恢复原状

工具每次运行都会把原值备份成 `.reg`，路径会打印在输出里：

```
%APPDATA%\PCLThemeUnlocker\PCL-theme-backup-<时间>.reg
```

双击导入即可还原。也可以直接删掉 `UiLauncherThemeHide2` 这个值，PCL2 会重新按彩蛋逻辑计算。

## 杀软误报

工具会写注册表，部分安全软件可能提示。源码只有 300 行，全部在 [`src/PCLThemeUnlocker.cs`](src/PCLThemeUnlocker.cs)，可自行审计或用 `build.ps1` 重新编译：

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

## 常见问题

**解锁后主题没变化？**
- 确认 PCL2 已完全退出再重开（托盘图标也要退）
- 确认运行工具的账户和运行 PCL2 的账户是同一个
- 用 `--dry-run` 看看识别码是否和 PCL2 显示的一致

**12~14 号主题还是不显示？**
个别版本可能额外校验 `UiLauncherThemeGold`，欢迎提 Issue 附上 `PCL\Log.txt`。

## 免责声明

仅供学习交流。隐藏主题本身是 PCL2 的彩蛋/赞助内容，如果喜欢请支持原作者（龙腾猫跃）。本工具只修改本机注册表的一个字符串，不修改 PCL2 程序文件，不联网，不上传任何数据。

## License

[Unlicense](LICENSE) — 公有领域，随意使用。
