// 我的专辑墙 · Windows 启动器
//
// 单文件 exe：把内嵌的 index.html 释放到一个固定的目录，再交给系统默认浏览器打开。
// 固定目录很关键——网页版的「上次界面 / 曲目缓存」都写在 localStorage 里，
// 而 file:// 的 localStorage 是按文件路径隔离的：每次换路径就等于换了一个新库。
using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;

static class Program
{
    [STAThread]
    static int Main(string[] args)
    {
        bool extractOnly = false;
        foreach (string a in args)
        {
            if (a == "/x" || a == "--extract-only") extractOnly = true;
        }

        try
        {
            string home = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
            string dir = Path.Combine(home, "AlbumWall", "app");
            Directory.CreateDirectory(dir);
            string html = Path.Combine(dir, "index.html");

            Assembly asm = Assembly.GetExecutingAssembly();
            string stamp = asm.GetName().Version.ToString();
            string stampFile = Path.Combine(dir, "build.txt");
            string have = File.Exists(stampFile) ? File.ReadAllText(stampFile).Trim() : "";

            if (!File.Exists(html) || have != stamp)
            {
                using (Stream s = asm.GetManifestResourceStream("index.html"))
                {
                    if (s == null) throw new InvalidOperationException("内嵌页面缺失");
                    using (GZipStream gz = new GZipStream(s, CompressionMode.Decompress))
                    using (FileStream fs = File.Create(html))
                    {
                        gz.CopyTo(fs);
                    }
                }
                File.WriteAllText(stampFile, stamp);
            }

            if (extractOnly) return 0;

            string profile = Path.Combine(home, "AlbumWall", "browser");
            Directory.CreateDirectory(profile);
            string exe = FindBrowser();
            if (exe != null)
            {
                // 用自带的浏览器配置目录打开：曲目缓存写在 localStorage 里，
                // 独立 profile 就不会被日常浏览器的清理/切换弄丢，也不会污染常用窗口
                var psi = new ProcessStartInfo(exe)
                {
                    UseShellExecute = false,
                    Arguments = "--app=\"" + new Uri(html).AbsoluteUri + "\""
                              + " --start-fullscreen"
                              + " --user-data-dir=\"" + profile + "\""
                              + " --no-first-run --no-default-browser-check"
                              + " --lang=zh-CN --disable-features=Translate,TranslateUI"
                };
                try
                {
                    Process.Start(psi);
                    return 0;
                }
                catch { /* 起不来就退回默认浏览器 */ }
            }
            Process.Start(new ProcessStartInfo(html) { UseShellExecute = true });
            return 0;
        }
        catch (Exception e)
        {
            try
            {
                string log = Path.Combine(
                    Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                    "AlbumWall", "error.log");
                Directory.CreateDirectory(Path.GetDirectoryName(log));
                File.AppendAllText(log, DateTime.Now + "  " + e + Environment.NewLine);
            }
            catch { }
            return 1;
        }
    }

    /// 找一个基于 Chromium 的浏览器（Edge 几乎每台 Windows 都有），找不到返回 null
    static string FindBrowser()
    {
        string[] names = { @"Microsoft\Edge\Application\msedge.exe", @"Google\Chrome\Application\chrome.exe" };
        string[] roots =
        {
            Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
            Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData)
        };
        foreach (string n in names)
        {
            foreach (string r in roots)
            {
                if (string.IsNullOrEmpty(r)) continue;
                string p = Path.Combine(r, n);
                if (File.Exists(p)) return p;
                // Chrome 安装在 LocalAppData 时多一层 Google\Chrome\Application
                string p2 = Path.Combine(r, "Google", "Chrome", "Application", "chrome.exe");
                if (n.Contains("Chrome") && File.Exists(p2)) return p2;
            }
        }
        return null;
    }
}
