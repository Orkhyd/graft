param([string]$Graft = '.\graft.exe', [string]$Out = '.\proof')
$ErrorActionPreference = 'Stop'
$Graft = (Resolve-Path $Graft).Path
$null = New-Item -ItemType Directory -Force $Out; $Out = (Resolve-Path $Out).Path
$home2 = "$Out\home"; $null = New-Item -ItemType Directory -Force "$home2\Graft\empty"
Add-Type -OutputType ConsoleApplication -OutputAssembly "$Out\claude.exe" -TypeDefinition @'
using System; using System.IO;
static class P { static void Main() { var asked = Console.In.ReadToEnd(); File.WriteAllText(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "asked.txt"), asked); System.Threading.Thread.Sleep(300); Console.Write(asked.Contains("<unwanted>") ? "or something else" : "and the rest"); } }
'@
Add-Type -OutputType WindowsApplication -OutputAssembly "$Out\Discord.exe" -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.IO; using System.Drawing; using System.Windows.Forms;
static class P { [STAThread] static void Main() {
  var dir = AppDomain.CurrentDomain.BaseDirectory; var sent = 0;
  var f = new Form { Text = "Chat", Width = 900, Height = 420, StartPosition = FormStartPosition.CenterScreen, TopMost = true, BackColor = Color.FromArgb(24, 24, 24) };
  var b = new TextBox { Multiline = true, AcceptsTab = true, Left = 30, Top = 220, Width = 820, Height = 90, Font = new Font("Segoe UI", 14), BackColor = Color.FromArgb(40, 40, 40), ForeColor = Color.White };
  b.KeyDown += (s, e) => { if (e.KeyCode == Keys.Enter) { e.SuppressKeyPress = true; sent++; } };
  f.Controls.Add(b); f.Shown += (s, e) => { f.Activate(); b.Focus(); };
  var t = new Timer { Interval = 40 }; t.Tick += (s, e) => {
    var ask = Path.Combine(dir, "set.txt"); if (File.Exists(ask)) { b.Text = File.ReadAllText(ask); File.Delete(ask); sent = 0; f.Activate(); b.Focus(); b.SelectionStart = b.Text.Length; }
    try { File.WriteAllText(Path.Combine(dir, "now.txt"), sent + "|" + b.Text); } catch (IOException) { } };
  t.Start(); Application.Run(f); } }
'@
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Drawing;
public static class Keys2 {
  [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string c, string t);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  public static void Tap(int vk) { uint x = vk == 0xA3 ? 1u : 0; keybd_event((byte)vk, 0, x, UIntPtr.Zero); System.Threading.Thread.Sleep(40); keybd_event((byte)vk, 0, x | 2, UIntPtr.Zero); System.Threading.Thread.Sleep(40); }
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
  public static void TrayMenu() { SetCursorPos(500, 500); PostMessageW(FindWindowW("Graft", null), 0x8005, IntPtr.Zero, (IntPtr)0x0205); }
  [DllImport("user32.dll")] static extern IntPtr SendMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern bool GetMenuItemRect(IntPtr h, IntPtr menu, uint item, out Area r);
  [DllImport("user32.dll")] static extern void mouse_event(uint flags, int x, int y, uint data, UIntPtr extra);
  [StructLayout(LayoutKind.Sequential)] struct Area { public int L, T, R, B; }
  public static void Click(int x, int y) { SetCursorPos(x, y); System.Threading.Thread.Sleep(80); mouse_event(2, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(40); mouse_event(4, 0, 0, 0, UIntPtr.Zero); }
  public static void ClickItem(uint item) { var menu = SendMessageW(FindWindowW("#32768", null), 0x01E1, IntPtr.Zero, IntPtr.Zero); Area r; GetMenuItemRect(IntPtr.Zero, menu, item, out r); Click((r.L + r.R) / 2, (r.T + r.B) / 2); }
  public static bool MenuOpen() { return FindWindowW("#32768", null) != IntPtr.Zero; }
  public static bool Label() { var h = FindWindowW("Graft", null); return h != IntPtr.Zero && IsWindowVisible(h); }
  static int Foot(Bitmap b, int x0, int x1, int y0, int y1) {
    double last = 0, best = 0; int at = -1;
    for (int y = y0; y <= y1; y++) { double ink = 0; for (int x = x0; x <= x1; x++) ink += Math.Abs(b.GetPixel(x, y).GetBrightness() - b.GetPixel(88, y0).GetBrightness()); if (last - ink > best) { best = last - ink; at = y; } last = ink; }
    return at; }
  public static string Feet(string path) { using (var b = new Bitmap(path)) {
    Func<int, int, bool> box = (x, y) => { var c = b.GetPixel(x, y); return Math.Abs(c.R - 40) < 2 && Math.Abs(c.G - 40) < 2 && Math.Abs(c.B - 46) < 2; };
    int top = 0, end = 0; for (int y = 150; y < 640; y++) if (box(88, y)) { if (top == 0) top = y; end = y; }
    if (top == 0) return "no box";
    int from = 0, to = 0; for (int x = 84; x < 500; x++) for (int y = top + 4; y < end - 4; y++) if (b.GetPixel(x, y).GetBrightness() > 0.8) { if (from == 0) from = x; to = x; }
    if (from == 0) return "no text";
    return Foot(b, from, to - 3, top + 4, end - 4) + "|" + Foot(b, to + 5, to + 60, top + 4, end - 4); } }
  public static void Shot(string path) { var r = System.Windows.Forms.Screen.PrimaryScreen.Bounds; using (var b = new Bitmap(r.Width, r.Height)) { using (var g = Graphics.FromImage(b)) g.CopyFromScreen(0, 0, 0, 0, r.Size); b.Save(path); } }
}
'@
$script:bad = 0
function Now { for ($i = 0; $i -lt 20; $i++) { try { return [IO.File]::ReadAllText("$Out\now.txt") } catch { Start-Sleep -Milliseconds 20 } }; '' }
function Wait-For([scriptblock]$What, [int]$Ms = 5000) { $c = [Diagnostics.Stopwatch]::StartNew(); while ($c.ElapsedMilliseconds -lt $Ms) { if (& $What) { return $true }; Start-Sleep -Milliseconds 30 }; $false }
function Check($Name, $Ok) { if ($Ok) { "ok   $Name" } else { $script:bad++; "FAIL $Name   box: $(Now)  label: $([Keys2]::Label())" } }
function Set-Draft($Text) { [IO.File]::WriteAllText("$Out\set.txt", $Text); $null = Wait-For { (Now) -eq "0|$Text" }; Start-Sleep -Milliseconds 150 }
function Ask { [Keys2]::Tap(0xA3); $null = Wait-For { Test-Path "$Out\asked.txt" }; Start-Sleep -Milliseconds 900; Remove-Item "$Out\asked.txt" -ErrorAction SilentlyContinue }

$env:PATH = "$Out;$env:PATH"; $env:LOCALAPPDATA = $home2
$chat = Start-Process "$Out\Discord.exe" -PassThru
$app = Start-Process $Graft -PassThru
try {
    $null = Wait-For { Test-Path "$Out\now.txt" }; Start-Sleep 2
    Set-Draft 'see you there'
    & $Graft read | Out-Host
    [Keys2]::Tap(0xA3); Check 'right Ctrl asks Claude' (Wait-For { Test-Path "$Out\asked.txt" })
    Start-Sleep -Milliseconds 900
    Check 'Claude gets the draft' ((Get-Content "$Out\asked.txt" -Raw) -match '<draft>see you there</draft>')
    Remove-Item "$Out\asked.txt" -ErrorAction SilentlyContinue
    Check 'the label shows, and nothing is typed yet' ([Keys2]::Label() -and (Now) -eq '0|see you there')
    [Keys2]::Shot("$Out\label.png")
    [Keys2]::Tap(9); Start-Sleep -Milliseconds 120; [Keys2]::Shot("$Out\held.png"); [Keys2]::Tap(9)
    Check 'Tab Tab adds it' (Wait-For { (Now) -eq '0|see you there and the rest' })
    Check 'the label goes' (-not [Keys2]::Label())
    Set-Draft 'one'; Ask; [Keys2]::Tap(0x1B); Start-Sleep -Milliseconds 300
    Check 'Esc drops it' ((Now) -eq '0|one' -and -not [Keys2]::Label())
    Set-Draft 'two'; Ask; Ask; [Keys2]::Tap(9); [Keys2]::Tap(9)
    Check 'asking again gives another' (Wait-For { (Now) -eq '0|two or something else' })
    Set-Draft 'a longer message that nearly fills the whole line of this box and'; Ask; [Keys2]::Shot("$Out\long.png"); [Keys2]::Tap(0x1B)
    Set-Draft ''; Ask; [Keys2]::Shot("$Out\empty.png"); [Keys2]::Tap(0x1B)
    Set-Draft 'three'; Ask; [Keys2]::Tap(13)
    Check 'Enter adds and sends once' (Wait-For { (Now) -eq '1|three and the rest' }); Start-Sleep -Milliseconds 400
    Check 'and only once' ((Now) -eq '1|three and the rest')
    Set-Draft 'four'; Ask; [Keys2]::Tap(9); Start-Sleep -Milliseconds 900
    Check 'a single Tab still reaches the app' ((Now) -eq "0|four`t")
    Set-Draft 'five'; [Keys2]::Tap(13); Start-Sleep -Milliseconds 200
    Check 'without an offer, Enter is just Enter' ((Now) -eq '1|five')
    Set-Draft 'six'; Ask; [Keys2]::Tap(0x41); Start-Sleep -Milliseconds 300
    Check 'typing on drops it' ((Now) -eq '0|sixa' -and -not [Keys2]::Label())
    Set-Draft 'nine'; Ask; [Keys2]::Click(700, 300); Start-Sleep -Milliseconds 300
    Check 'a click drops it' (-not [Keys2]::Label())
    function Pick($Item) { [Keys2]::TrayMenu(); $null = Wait-For { [Keys2]::MenuOpen() }; Start-Sleep -Milliseconds 250; if ($Item -eq 0) { [Keys2]::Shot("$Out\menu.png") }; [Keys2]::ClickItem($Item); Start-Sleep -Milliseconds 400; if ($Item -eq 0) { [Keys2]::Click(600, 450); Start-Sleep -Milliseconds 200 } }
    function Starts { (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run').'Graft' }
    Pick 0; Set-Draft 'seven'; Ask
    Check 'paused from the tray, right Ctrl does nothing' ((Now) -eq '0|seven' -and -not [Keys2]::Label())
    Pick 0; Set-Draft 'eight'; Ask; [Keys2]::Tap(9); [Keys2]::Tap(9)
    Check 'and works again after' (Wait-For { (Now) -eq '0|eight and the rest' })
    Pick 1; Check 'Start with Windows turns on' ((Starts) -eq "`"$Graft`"")
    Pick 1; Check 'and off' (-not (Starts))
    Check 'Graft is still running' (-not $app.HasExited)
    Pick 7; Check 'Exit closes it' (Wait-For { $app.HasExited })
    $app = Start-Process $Graft -PassThru; Start-Sleep 1
    Remove-Item "$Out\asked.txt" -ErrorAction SilentlyContinue
    $page = '<title>Room</title><body style="background:#1b1b1f;color:#eee;font:16px Inter,Segoe UI,sans-serif"><p>Ana: are you coming tonight?</p><div id=b contenteditable role=textbox style="margin-top:220px;padding:12px;background:#28282e;border-radius:10px;line-height:24px;outline:0">see you there</div><script>b.focus();let r=document.createRange();r.selectNodeContents(b);r.collapse(false);getSelection().removeAllRanges();getSelection().addRange(r);addEventListener("keydown",e=>{if(e.key=="F2"){e.preventDefault();b.style.zoom=[.9,1.1,1.2,1.35][n++]}});let n=0;setInterval(()=>document.title="Room|"+b.innerText,50)</script>'
    $serve = Start-Job -ArgumentList $page { param($page) $l = [Net.HttpListener]::new(); $l.Prefixes.Add('http://localhost:8123/'); $l.Start(); $bytes = [Text.Encoding]::UTF8.GetBytes($page); while ($true) { $c = $l.GetContext(); $c.Response.ContentType = 'text/html; charset=utf-8'; $c.Response.OutputStream.Write($bytes, 0, $bytes.Length); $c.Response.Close() } }
    $chat | Stop-Process -Force
    $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
    Start-Process $edge "--user-data-dir=`"$Out\edge`" --no-first-run --no-default-browser-check --window-size=900,600 --window-position=60,60 http://localhost:8123/"
    function Room { (Get-Process msedge -ErrorAction SilentlyContinue | Where-Object MainWindowTitle -like 'Room*').MainWindowTitle }
    $null = Wait-For { Room } 15000; Start-Sleep 3
    & $Graft read | Out-Host
    Ask; [Keys2]::Shot("$Out\browser.png")
    foreach ($zoom in '1', '0.9', '1.1', '1.2', '1.35') {
        if ($zoom -ne '1') { [Keys2]::Tap(0x1B); [Keys2]::Tap(0x71); Start-Sleep -Milliseconds 500; & $Graft read | Select-Object -Last 1 | Out-Host; Ask; [Keys2]::Shot("$Out\zoom-$zoom.png") }
        $feet = [Keys2]::Feet($(if ($zoom -eq '1') { "$Out\browser.png" } else { "$Out\zoom-$zoom.png" }))
        Check "the grey text stands on the same row at zoom $zoom ($feet)" ($feet -match '^(\d+)\|\1$')
    }
    [Keys2]::Tap(9); [Keys2]::Tap(9)
    Check 'it works in a web page' (Wait-For { (Room) -match 'see you there (and the rest|or something else)' })
    [Keys2]::Shot("$Out\browser-after.png")
    Start-Sleep 5
    Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force
    Copy-Item "$Out\Discord.exe" "$Out\Codex.exe"; Remove-Item "$Out\now.txt" -ErrorAction SilentlyContinue
    $chat = Start-Process "$Out\Codex.exe" -PassThru; $null = Wait-For { Test-Path "$Out\now.txt" }; Start-Sleep 2
    Set-Draft 'look at the page about rooms I saw today'; [Keys2]::Tap(0x20)
    Check 'a page seen before is offered' (Wait-For { [Keys2]::Label() })
    Start-Sleep -Milliseconds 500; [Keys2]::Shot("$Out\link.png")
    [Keys2]::Tap(9); [Keys2]::Tap(9)
    Check 'Tab Tab adds its address' (Wait-For { (Now) -like '*http://localhost:8123/*' })
    [Keys2]::Tap(0x20); Start-Sleep -Milliseconds 900
    Check 'and it is not offered twice' (-not [Keys2]::Label())
    Set-Draft 'nothing to see here'; [Keys2]::Tap(0x20); Start-Sleep -Milliseconds 900
    Check 'plain words get no offer' (-not [Keys2]::Label())
    [Keys2]::TrayMenu(); $null = Wait-For { [Keys2]::MenuOpen() }; Start-Sleep -Milliseconds 250; [Keys2]::ClickItem(7)
    Check 'Exit writes the memory' ((Wait-For { $app.HasExited }) -and (Test-Path "$home2\Graft\memory.graft"))
    Check 'which holds no clear text' (-not (Select-String -Path "$home2\Graft\memory.graft" -Pattern 'localhost|Room' -Quiet))
    & $Graft stats | Out-Host
}
finally { Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; [Keys2]::Shot("$Out\end.png"); $app, $chat | Where-Object { -not $_.HasExited } | Stop-Process -Force }
if ($script:bad) { exit 1 }
