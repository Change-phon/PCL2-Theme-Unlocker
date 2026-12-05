# PCL2 隐藏主题解锁工具

**版本 1.0.0** · 2026-12-01 · 适用于 PCL2 正式版

PCL2 的隐藏主题默认处于锁定状态。本工具仅修改注册表中的解锁字段，不修改 PCL 程序文件。

本项目基于 [zero-delimiter/PCLThemeUnlocker](https://github.com/zero-delimiter/PCLThemeUnlocker) 重写。原项目仅提供 C++ 源码，本项目使用 C# 实现并提供可执行文件。

## 使用方法

1. 下载 [`dist/PCLThemeUnlocker.exe`](dist/PCLThemeUnlocker.exe)，或前往 [Releases](https://github.com/Change-phon/PCL2-Theme-Unlocker/releases)
2. 完全退出 PCL2（包括托盘图标）
3. 运行解锁工具
4. 打开 PCL2 →「设置 → 个性化 → 主题」

解锁数据与本机识别码绑定，更换电脑后需重新生成。原注册表值会备份至 `%APPDATA%\PCLThemeUnlocker\`。

## 命令行安装

```powershell
irm https://raw.githubusercontent.com/Change-phon/PCL2-Theme-Unlocker/main/quickstart.ps1 | iex
```

如 raw.githubusercontent.com 无法访问，可使用 jsDelivr 镜像：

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

## 命令行参数

| 参数 | 说明 |
| --- | --- |
| 无 | 解锁全部主题 |
| `-n` / `--dry-run` | 仅显示识别码与解锁数据，不写入注册表 |
| `--max=N` | 解锁 `0..N` 号主题，默认 `14` |
| `-h` / `--help` | 显示帮助 |

## 修改说明

本工具仅修改以下注册表项：

```
HKCU\Software\PCL\UiLauncherThemeHide2
```

该值为加密后的主题序号，与本机识别码绑定。工具不进行网络请求。

## 恢复原状

每次运行都会将原值备份为 `.reg` 文件，路径会在运行时输出，双击导入即可恢复。

也可直接删除 `UiLauncherThemeHide2`，由 PCL2 重新计算。

## 故障排查

- 确认 PCL2 已完全退出，包括托盘图标
- 确认运行工具与 PCL2 使用同一 Windows 账户
- 使用 `--dry-run` 对比识别码
- 12～14 号主题可能还会校验 `UiLauncherThemeGold`，可附 `PCL\Log.txt` 提交 Issue

本工具需要写入注册表，部分安全软件可能产生误报。源码位于 [`src/PCLThemeUnlocker.cs`](src/PCLThemeUnlocker.cs)。

隐藏主题属于 PCL2 的彩蛋/赞助内容，建议支持原作者龙腾猫跃。

[![动态](https://img.shields.io/badge/动态-BiliBili-00A4DB?style=flat&labelColor=444444&logoSize=auto)](https://space.bilibili.com/11343203/dynamic)
[![赞助](https://img.shields.io/badge/赞助-爱发电-946ce6?style=flat&labelColor=444444&logoSize=auto)](https://meloong.com/afd/a/LTCat)

## 界面截图

![PCL2 主题页](docs/theme.png)

![工具输出](docs/run.png)

## 许可

本项目源码公开，按 [PolyForm Noncommercial 1.0.0](LICENSE) 授权，仅允许非商业使用。商业使用需另行获得授权，可通过仓库 Issue 联系作者。
