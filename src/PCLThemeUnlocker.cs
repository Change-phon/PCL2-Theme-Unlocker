// PCL2 隐藏主题解锁工具
// 将 HKCU\Software\PCL\UiLauncherThemeHide2 写成本机专属的加密串，
// 其明文为已解锁主题序号列表（默认 0|1|2|...|14）。
//
// PolyForm Noncommercial 1.0.0. 算法来源：zero-delimiter/PCLThemeUnlocker。

using System;
using System.Globalization;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Win32;

internal static class Program
{
    private const string Version      = "1.0.0";
    private const string RegSubKey    = @"Software\PCL";
    private const string ValueName    = "UiLauncherThemeHide2";
    private const string BackupFolder = "PCLThemeUnlocker";
    private const int    MaxTheme     = 14;

    private static int Main(string[] args)
    {
        bool dryRun = false;
        int  maxTheme = MaxTheme;

        foreach (string raw in args)
        {
            string a = raw.Trim();
            if (a == "-n" || a == "--dry-run") { dryRun = true; continue; }
            if (a == "-h" || a == "--help" || a == "-?" || a == "/?") { PrintHelp(); return 0; }
            if (a.StartsWith("--max=", StringComparison.Ordinal))
            {
                if (!int.TryParse(a.Substring(6), NumberStyles.Integer, CultureInfo.InvariantCulture, out maxTheme)
                    || maxTheme < 0 || maxTheme > 99)
                {
                    WriteError("--max 需要 0..99 之间的整数");
                    return 2;
                }
                continue;
            }
            WriteError("未知参数：" + a);
            PrintHelp();
            return 2;
        }

        try
        {
            return Run(dryRun, maxTheme);
        }
        catch (UnauthorizedAccessException ex)
        {
            WriteError("没有权限写入注册表：" + ex.Message);
            WriteError("请确认当前账户是此电脑的使用者，且安全软件没有拦截注册表写入。");
            return 1;
        }
        catch (Exception ex)
        {
            WriteError("发生错误：" + ex.Message);
            return 1;
        }
        finally
        {
            if (!Console.IsInputRedirected)
            {
                Console.WriteLine();
                Console.Write("按任意键退出...");
                try { Console.ReadKey(true); } catch { }
            }
        }
    }

    private static int Run(bool dryRun, int maxTheme)
    {
        Header();

        string lastConfig = ReadMachineId();
        string identify = ReadIdentify();

        string combined = lastConfig.ToUpperInvariant().Replace("{", "").Replace("}", "") + identify;
        string hashHex = GetHash(combined).ToString("X16", CultureInfo.InvariantCulture);
        string hardwareId = hashHex.Substring(4, 4) + "-" + hashHex.Substring(12, 4) + "-"
                          + hashHex.Substring(0, 4) + "-" + hashHex.Substring(8, 4);

        StringBuilder sb = new StringBuilder();
        for (int i = 0; i <= maxTheme; i++)
        {
            if (i > 0) sb.Append('|');
            sb.Append(i.ToString(CultureInfo.InvariantCulture));
        }
        string target = sb.ToString();
        string unlockKey = Encrypt(target, "PCL" + hardwareId);

        string current = ReadValue();
        string currentPlain = null;
        if (!string.IsNullOrEmpty(current))
            currentPlain = TryDecrypt(current, "PCL" + hardwareId);

        Console.WriteLine("识别码  : " + hardwareId);
        Console.WriteLine("当前状态: " + Describe(currentPlain));
        Console.WriteLine("解锁目标: " + target + "  (" + (maxTheme + 1) + " 个主题)");
        Console.WriteLine("解锁密钥: " + unlockKey);
        Console.WriteLine();

        if (string.Equals(current, unlockKey, StringComparison.Ordinal))
        {
            Console.WriteLine("已经是解锁状态，无需重复操作。");
            Console.WriteLine("如果主题仍未出现，请完全退出 PCL2 再重新打开。");
            return 0;
        }

        if (dryRun)
        {
            Console.WriteLine("[DryRun] 未写入注册表。");
            return 0;
        }

        string backupPath = WriteBackup(current);
        if (backupPath != null)
            Console.WriteLine("已备份原值: " + backupPath);

        using (RegistryKey key = Registry.CurrentUser.CreateSubKey(RegSubKey, RegistryKeyPermissionCheck.ReadWriteSubTree))
        {
            if (key == null)
            {
                WriteError("无法打开注册表项 HKCU\\" + RegSubKey);
                return 1;
            }
            key.SetValue(ValueName, unlockKey, RegistryValueKind.String);
            string check = key.GetValue(ValueName) as string;
            if (!string.Equals(check, unlockKey, StringComparison.Ordinal))
            {
                WriteError("写入校验失败，注册表可能被安全软件拦截。");
                return 1;
            }
        }

        Console.ForegroundColor = ConsoleColor.Green;
        Console.WriteLine("解锁完成，共 " + (maxTheme + 1) + " 个主题。");
        Console.ResetColor();
        Console.WriteLine("请完全退出 PCL2 再重新打开，然后到「设置 → 个性化 → 主题」查看。");
        if (backupPath != null)
            Console.WriteLine("如需恢复原状，双击上面的备份 .reg 文件即可。");
        return 0;
    }

    private static void Header()
    {
        Console.ForegroundColor = ConsoleColor.Cyan;
        Console.WriteLine("========================================");
        Console.WriteLine("  PCL2 隐藏主题解锁工具  v" + Version);
        Console.WriteLine("========================================");
        Console.ResetColor();
    }

    private static void PrintHelp()
    {
        Console.WriteLine("用法: PCLThemeUnlocker.exe [选项]");
        Console.WriteLine();
        Console.WriteLine("  (无参数)      解锁全部隐藏主题");
        Console.WriteLine("  -n, --dry-run  只显示识别码与解锁密钥，不写注册表");
        Console.WriteLine("  --max=N        解锁 0..N 号主题（默认 14，即 15 个）");
        Console.WriteLine("  -h, --help     显示本帮助");
    }

    private static string ReadMachineId()
    {
        object v = Registry.GetValue(@"HKEY_LOCAL_MACHINE\SYSTEM\HardwareConfig", "LastConfig", null);
        string s = v as string;
        if (string.IsNullOrEmpty(s))
            throw new InvalidOperationException("读取 HKLM\\SYSTEM\\HardwareConfig\\LastConfig 失败");
        return s;
    }

    private static string ReadIdentify()
    {
        object v = Registry.GetValue(@"HKEY_CURRENT_USER\" + RegSubKey, "Identify", null);
        string s = v as string;
        if (string.IsNullOrEmpty(s))
            throw new InvalidOperationException(
                "读取 HKCU\\" + RegSubKey + "\\Identify 失败，请先运行一次 PCL2 再使用本工具");
        return s;
    }

    private static string ReadValue()
    {
        object v = Registry.GetValue(@"HKEY_CURRENT_USER\" + RegSubKey, ValueName, null);
        return v as string;
    }

    private static string Describe(string plain)
    {
        if (plain == null) return "(无 / 无法解析)";
        string[] parts = plain.Split('|');
        return plain + "  (" + parts.Length + " 个主题)";
    }

    private static string WriteBackup(string current)
    {
        try
        {
            string dir = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), BackupFolder);
            Directory.CreateDirectory(dir);

            string file = Path.Combine(dir,
                "PCL-theme-backup-" + DateTime.Now.ToString("yyyyMMdd-HHmmss", CultureInfo.InvariantCulture) + ".reg");

            StringBuilder sb = new StringBuilder();
            sb.AppendLine("Windows Registry Editor Version 5.00");
            sb.AppendLine();
            sb.AppendLine("[HKEY_CURRENT_USER\\" + RegSubKey + "]");
            sb.AppendLine(current == null
                ? "\"" + ValueName + "\"=-"
                : "\"" + ValueName + "\"=\"" + current + "\"");

            File.WriteAllText(file, sb.ToString(), Encoding.Unicode);
            return file;
        }
        catch
        {
            return null;
        }
    }

    // ---- 算法部分：与原 C++ 工具逐位一致 ----

    private static ulong GetHash(string input)
    {
        unchecked
        {
            ulong num = 5381UL;
            foreach (char c in input)
                num = (num << 5) ^ num ^ (ulong)(byte)c;
            return num ^ 12218072394304324399UL;
        }
    }

    private static string GetSecretKey(string key)
    {
        if (string.IsNullOrEmpty(key)) return "@;$ Abv2";
        string s = GetHash(key).ToString(CultureInfo.InvariantCulture);
        if (s.Length > 8) return s.Substring(0, 8);
        string padded = s;
        while (padded.Length < 8) padded += 'X';
        return padded.Substring(s.Length) + s;
    }

    private static string Encrypt(string plainText, string key)
    {
        using (DES des = DES.Create())
        {
            des.Mode = CipherMode.CBC;
            des.Padding = PaddingMode.PKCS7;
            des.Key = Encoding.ASCII.GetBytes(GetSecretKey(key));
            des.IV = Encoding.ASCII.GetBytes("95168702");
            byte[] plain = Encoding.ASCII.GetBytes(plainText);
            using (ICryptoTransform enc = des.CreateEncryptor())
                return Convert.ToBase64String(enc.TransformFinalBlock(plain, 0, plain.Length));
        }
    }

    private static string TryDecrypt(string b64, string key)
    {
        try
        {
            using (DES des = DES.Create())
            {
                des.Mode = CipherMode.CBC;
                des.Padding = PaddingMode.PKCS7;
                des.Key = Encoding.ASCII.GetBytes(GetSecretKey(key));
                des.IV = Encoding.ASCII.GetBytes("95168702");
                byte[] ct = Convert.FromBase64String(b64);
                using (ICryptoTransform dec = des.CreateDecryptor())
                    return Encoding.ASCII.GetString(dec.TransformFinalBlock(ct, 0, ct.Length));
            }
        }
        catch
        {
            return null;
        }
    }

    private static void WriteError(string message)
    {
        Console.ForegroundColor = ConsoleColor.Red;
        Console.Error.WriteLine("错误：" + message);
        Console.ResetColor();
    }
}
