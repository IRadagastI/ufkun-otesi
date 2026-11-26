// Ufkun Ötesi başlatıcısı: oyunu (gömülü index.html) internetsiz, tam ekran bir pencerede açar.
// Microsoft Edge (Windows 10/11'de hazır gelir) uygulama kipinde kullanılır; yoksa Chrome, o da yoksa varsayılan tarayıcı.
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("Ufkun Ötesi")]
[assembly: AssemblyProduct("Ufkun Ötesi – Coğrafi Keşifler")]
[assembly: AssemblyDescription("7. sınıf Sosyal Bilgiler Coğrafi Keşifler oyunu")]
[assembly: AssemblyVersion("1.0.0.0")]

static class Launcher
{
    [STAThread]
    static void Main()
    {
        try
        {
            string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "UfkunOtesi");
            string game = Path.Combine(dir, "oyun");
            Directory.CreateDirectory(game);
            string html = Path.Combine(game, "index.html");

            using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("index.html"))
            using (FileStream f = File.Create(html))
                s.CopyTo(f);

            string url = new Uri(html).AbsoluteUri;
            string browser = FindBrowser();
            if (browser == null)
            {
                Process.Start(html);
                return;
            }
            // Ayrı profil: öğrenci ilerlemesi korunur, açık tarayıcı pencereleri etkilenmez.
            string profile = Path.Combine(dir, "profil");
            string args = "--app=\"" + url + "\" --start-fullscreen --user-data-dir=\"" + profile + "\"" +
                          " --no-first-run --no-default-browser-check --disable-sync --disable-features=Translate,msEdgeTranslate" +
                          " --allow-file-access-from-files";
            Process.Start(new ProcessStartInfo(browser, args) { UseShellExecute = false });
        }
        catch (Exception e)
        {
            MessageBox.Show("Oyun açılamadı:\n" + e.Message, "Ufkun Ötesi", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    static string FindBrowser()
    {
        string[] roots = {
            Environment.GetEnvironmentVariable("ProgramFiles(x86)"),
            Environment.GetEnvironmentVariable("ProgramFiles"),
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData)
        };
        string[] rel = { @"Microsoft\Edge\Application\msedge.exe", @"Google\Chrome\Application\chrome.exe" };
        foreach (string r in rel)
            foreach (string root in roots)
            {
                if (string.IsNullOrEmpty(root)) continue;
                string p = Path.Combine(root, r);
                if (File.Exists(p)) return p;
            }
        return null;
    }
}
