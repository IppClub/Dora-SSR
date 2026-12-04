using System;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Principal;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Windows.Forms;

internal static class ReviewLauncher
{
    private delegate bool EnumWindow(IntPtr window, IntPtr data);
    [DllImport("user32.dll")] private static extern bool EnumWindows(EnumWindow callback, IntPtr data);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr window, out uint pid);
    [DllImport("user32.dll")] private static extern bool IsWindowVisible(IntPtr window);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetClassName(IntPtr window, StringBuilder text, int size);
    [DllImport("user32.dll")] private static extern bool EnumChildWindows(IntPtr parent, EnumWindow callback, IntPtr data);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern IntPtr SendMessageTimeout(IntPtr hwnd, uint message, UIntPtr size, StringBuilder text, uint flags, uint timeout, out UIntPtr result);
    [DllImport("user32.dll")] private static extern bool PostMessage(IntPtr window, uint message, IntPtr wparam, IntPtr lparam);
    private static readonly string logDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "AtomPie", "DoraReview");
    private const string prefix = "dora-ssr://open";

    private static void Log(string message)
    {
        try
        {
            Directory.CreateDirectory(logDir);
            File.AppendAllText(Path.Combine(logDir, "launcher.log"), DateTime.Now.ToString("s") + " " + message + Environment.NewLine);
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
    }

    private static bool IsProjectLink(string link)
    {
        if (link.Length > 2048 || !link.StartsWith(prefix, StringComparison.Ordinal)) return false;
        string query = link.Substring(prefix.Length);
        if (query.StartsWith("/", StringComparison.Ordinal)) query = query.Substring(1);
        if (!query.StartsWith("?repo=", StringComparison.Ordinal) || link.IndexOf('"') >= 0) return false;
        string repo = Uri.UnescapeDataString(query.Substring(6));
        if (repo.EndsWith("/", StringComparison.Ordinal)) repo = repo.Substring(0, repo.Length - 1);
        return Regex.IsMatch(repo, @"\Ahttps://(github\.com|atomgit\.com|gitee\.com|gitcode\.com)/(?!\.{1,2}/)[A-Za-z0-9_.-]+/(?!\.{1,2}\z)[A-Za-z0-9_.-]+\z");
    }

    private static void InspectWindows(int processId, out bool ready, out IntPtr d3dError)
    {
        bool shown = false;
        IntPtr dialog = IntPtr.Zero;
        EnumWindows(delegate(IntPtr window, IntPtr unused) {
            uint pid;
            GetWindowThreadProcessId(window, out pid);
            if (pid != processId || !IsWindowVisible(window)) return true;
            var cls = new StringBuilder(80);
            GetClassName(window, cls, cls.Capacity);
            if (cls.ToString() == "SDL_app") shown = true;
            if (cls.ToString() == "#32770")
            {
                EnumChildWindows(window, delegate(IntPtr control, IntPtr ignored) {
                    var text = new StringBuilder(512);
                    UIntPtr copied;
                    SendMessageTimeout(control, 0x000D, (UIntPtr)text.Capacity, text, 2, 200, out copied);
                    if (text.ToString().Contains("Dora SSR could not initialize Direct3D 12")) dialog = window;
                    return dialog == IntPtr.Zero;
                }, IntPtr.Zero);
            }
            return true;
        }, IntPtr.Zero);
        ready = shown;
        d3dError = dialog;
    }

    private static bool StartBackend(string backend, string link)
    {
        var dir = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, backend);
        var info = new ProcessStartInfo(Path.Combine(dir, "Dora.exe"), link == null ? "" : "\"" + link + "\"");
        info.WorkingDirectory = dir;
        info.UseShellExecute = false;
        Log("Starting " + backend);
        try
        {
            using (var child = Process.Start(info))
            {
                var elapsed = Stopwatch.StartNew();
                while (!child.WaitForExit(80))
                {
                    bool ready;
                    IntPtr dialog;
                    InspectWindows(child.Id, out ready, out dialog);
                    if (dialog != IntPtr.Zero && backend == "d3d12")
                    {
                        Log("Direct3D 12 initialization dialog; selecting No and retrying.");
                        PostMessage(dialog, 0x0111, (IntPtr)7, IntPtr.Zero);
                        if (!child.WaitForExit(5000)) StopUnstarted(child);
                        return false;
                    }
                    if (ready)
                    {
                        Log(backend + " renderer window ready, pid " + child.Id);
                        return true;
                    }
                    if (elapsed.Elapsed.TotalSeconds >= 120)
                    {
                        Log(backend + " showed no renderer window within 120 seconds.");
                        StopUnstarted(child);
                        return false;
                    }
                }
                // The engine returns zero when it hands the link to an existing instance.
                Log(backend + " exit " + child.ExitCode);
                return child.ExitCode == 0;
            }
        }
        catch (Win32Exception e) { Log(backend + ": " + e.Message); return false; }
    }

    private static void StopUnstarted(Process child)
    {
        try { child.Kill(); }
        catch (InvalidOperationException) { }
        child.WaitForExit();
    }

    [STAThread]
    private static int Main(string[] args)
    {
        if (args.Length > 1 || (args.Length == 1 && !IsProjectLink(args[0]))) return 2;
        string link = args.Length == 1 ? args[0] : null;
        string sid = WindowsIdentity.GetCurrent().User.Value;
        using (var gate = new Mutex(false, @"Local\AtomPie.DoraReview.Start." + sid))
        {
            try { gate.WaitOne(); } catch (AbandonedMutexException) { }
            try
            {
                if (StartBackend("d3d12", link) || StartBackend("opengl", link)) return 0;
            }
            finally { gate.ReleaseMutex(); }
        }
        MessageBox.Show("普通版与 OpenGL 版都未能启动。启动记录位于：\n" + Path.Combine(logDir, "launcher.log"),
            "原子派 · Dora 启动失败", MessageBoxButtons.OK, MessageBoxIcon.Error);
        return 1;
    }
}
