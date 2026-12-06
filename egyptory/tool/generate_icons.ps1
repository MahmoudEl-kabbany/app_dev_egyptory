<#
  Generates the Android launcher icons (legacy mipmaps + adaptive foreground)
  and the iOS AppIcon set from the two PNGs in docs/logo. No packages needed:
  it only uses System.Drawing, which ships with Windows PowerShell.

    powershell -ExecutionPolicy Bypass -File tool/generate_icons.ps1

  Source files (docs/logo):  launcher_icon (1).png      full icon, sky-tint background
                             launcher_foreground (1).png  mark with transparent padding
  Adaptive icon background colour: #E8F0FF (values/ic_launcher_background.xml).
#>
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$logo = Resolve-Path (Join-Path $root '..\docs\logo')
$iconSrc = Join-Path $logo 'launcher_icon (1).png'
$fgSrc = Join-Path $logo 'launcher_foreground (1).png'

function Save-Resized([string]$src, [string]$dest, [int]$size, [bool]$opaque) {
  $img = [System.Drawing.Image]::FromFile($src)
  try {
    $fmt = if ($opaque) { [System.Drawing.Imaging.PixelFormat]::Format24bppRgb } else { [System.Drawing.Imaging.PixelFormat]::Format32bppArgb }
    $bmp = New-Object System.Drawing.Bitmap($size, $size, $fmt)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    if ($opaque) { $g.Clear([System.Drawing.ColorTranslator]::FromHtml('#E8F0FF')) }
    $g.DrawImage($img, 0, 0, $size, $size)
    $g.Dispose()
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    $bmp.Save($dest, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
  } finally { $img.Dispose() }
}

# ---- Android ---------------------------------------------------------------
$res = Join-Path $root 'android\app\src\main\res'
$legacy = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
$adaptive = @{ 'mdpi' = 108; 'hdpi' = 162; 'xhdpi' = 216; 'xxhdpi' = 324; 'xxxhdpi' = 432 }
foreach ($d in $legacy.Keys) {
  Save-Resized $iconSrc (Join-Path $res "mipmap-$d\ic_launcher.png") $legacy[$d] $true
  Save-Resized $fgSrc (Join-Path $res "mipmap-$d\ic_launcher_foreground.png") $adaptive[$d] $false
}
New-Item -ItemType Directory -Force (Join-Path $res 'mipmap-anydpi-v26') | Out-Null
Set-Content -Encoding UTF8 (Join-Path $res 'mipmap-anydpi-v26\ic_launcher.xml') @'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
'@
Set-Content -Encoding UTF8 (Join-Path $res 'values\ic_launcher_background.xml') @'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#E8F0FF</color>
</resources>
'@

# ---- iOS (sizes come from the existing Contents.json) ------------------------
$set = Join-Path $root 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
$contents = Get-Content (Join-Path $set 'Contents.json') -Raw | ConvertFrom-Json
foreach ($i in $contents.images) {
  $pt = [double](($i.size -split 'x')[0])
  $scale = [int]($i.scale -replace 'x', '')
  Save-Resized $iconSrc (Join-Path $set $i.filename) ([int][math]::Round($pt * $scale)) $true
}
Write-Host 'Launcher icons generated.'
