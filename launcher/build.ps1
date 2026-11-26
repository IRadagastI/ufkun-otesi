# Ufkun Ötesi .exe derleme betiği. Kullanım:  powershell -ExecutionPolicy Bypass -File launcher\build.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null
$ico = Join-Path $PSScriptRoot 'ufkun.ico'

# Simge: pusula gülü (256 px PNG, ICO içine gömülü)
Add-Type -AssemblyName System.Drawing
$n = 256
$bmp = New-Object System.Drawing.Bitmap $n, $n
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::Transparent)
$sea = New-Object System.Drawing.Drawing2D.LinearGradientBrush ([System.Drawing.Point]::new(0,0)), ([System.Drawing.Point]::new(0,$n)), ([System.Drawing.Color]::FromArgb(31,106,148)), ([System.Drawing.Color]::FromArgb(10,42,64))
$g.FillEllipse($sea, 6, 6, $n-12, $n-12)
$gold = [System.Drawing.Color]::FromArgb(217,165,33)
$g.DrawEllipse((New-Object System.Drawing.Pen $gold, 10), 11, 11, $n-22, $n-22)
$c = $n / 2
function Star($len, $w, $brush, $rot) {
  for ($i = 0; $i -lt 4; $i++) {
    $a = [Math]::PI / 2 * $i + $rot
    $tip = [System.Drawing.PointF]::new($c + [Math]::Cos($a) * $len, $c + [Math]::Sin($a) * $len)
    $l = [System.Drawing.PointF]::new($c + [Math]::Cos($a + [Math]::PI/2) * $w, $c + [Math]::Sin($a + [Math]::PI/2) * $w)
    $r = [System.Drawing.PointF]::new($c + [Math]::Cos($a - [Math]::PI/2) * $w, $c + [Math]::Sin($a - [Math]::PI/2) * $w)
    $g.FillPolygon($brush, [System.Drawing.PointF[]]@($tip, $l, [System.Drawing.PointF]::new($c,$c), $r))
  }
}
Star 70 14 (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(245,234,208))) ([Math]::PI/4)
Star 100 20 (New-Object System.Drawing.SolidBrush $gold) 0
$g.FillPolygon((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(181,69,46))), [System.Drawing.PointF[]]@([System.Drawing.PointF]::new($c, $c-100), [System.Drawing.PointF]::new($c-20, $c), [System.Drawing.PointF]::new($c+20, $c)))
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(59,42,23))), $c-12, $c-12, 24, 24)
$ms = New-Object System.IO.MemoryStream
$bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
$png = $ms.ToArray()
$fs = [System.IO.File]::Create($ico); $bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]1)
$bw.Write([Byte]0); $bw.Write([Byte]0); $bw.Write([Byte]0); $bw.Write([Byte]0)
$bw.Write([UInt16]1); $bw.Write([UInt16]32); $bw.Write([UInt32]$png.Length); $bw.Write([UInt32]22)
$bw.Write($png); $bw.Close()
$bmp.Save((Join-Path $PSScriptRoot 'ufkun.png'), [System.Drawing.Imaging.ImageFormat]::Png)

# Derleme (.NET Framework 4 csc, Windows'ta hazır gelir)
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$out = Join-Path $dist 'UfkunOtesi.exe'
& $csc /nologo /target:winexe /optimize+ /codepage:65001 "/out:$out" "/win32icon:$ico" `
  "/resource:$(Join-Path $root 'index.html'),index.html" /reference:System.Windows.Forms.dll `
  (Join-Path $PSScriptRoot 'Launcher.cs')
if ($LASTEXITCODE -ne 0) { throw 'Derleme başarısız' }
Get-Item $out | Select-Object Name, Length
