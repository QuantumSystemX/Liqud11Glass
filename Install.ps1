# WinCustom — Liquid Glass Edition
# Windows 11 / Windows PowerShell 5.1

$ErrorActionPreference = 'Stop'

$OutputDir = Join-Path $env:USERPROFILE 'Pictures\WinCustom\LiquidGlass'
$BackupDir = Join-Path $OutputDir 'Backup'
New-Item -ItemType Directory -Force -Path $OutputDir, $BackupDir | Out-Null

Write-Host 'WinCustom — Liquid Glass Edition' -ForegroundColor Magenta
Write-Host 'Saving current personalization settings...' -ForegroundColor Cyan

$RegistryKeys = @(
    'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize',
    'HKCU\Control Panel\Desktop',
    'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
)
foreach ($Key in $RegistryKeys) {
    $SafeName = ($Key -replace '[\\:]', '_') + '.reg'
    $BackupFile = Join-Path $BackupDir $SafeName
    if (-not (Test-Path $BackupFile)) {
        & reg.exe export $Key $BackupFile /y 2>$null | Out-Null
    }
}

$DesktopKey = 'HKCU:\Control Panel\Desktop'
$OriginalWallpaper = (Get-ItemProperty -Path $DesktopKey -Name Wallpaper -ErrorAction SilentlyContinue).Wallpaper
$WallpaperBackupFile = Join-Path $BackupDir 'original-wallpaper.txt'
if (($null -ne $OriginalWallpaper) -and (-not (Test-Path $WallpaperBackupFile))) {
    Set-Content -Path $WallpaperBackupFile -Value $OriginalWallpaper -Encoding UTF8
}

Add-Type -AssemblyName System.Drawing

if (-not ('WinCustomNativeMethods' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class WinCustomNativeMethods {
    [DllImport("user32.dll", SetLastError=true, CharSet=CharSet.Auto)]
    public static extern bool SystemParametersInfo(int action, int param, string value, int update);
    [DllImport("user32.dll", SetLastError=true)]
    public static extern bool DestroyIcon(IntPtr handle);
}
'@
}

function New-Glow {
    param(
        [System.Drawing.Graphics]$Graphics,
        [float]$X, [float]$Y, [float]$Width, [float]$Height,
        [System.Drawing.Color]$CenterColor
    )
    $Path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $Path.AddEllipse($X, $Y, $Width, $Height)
    $Brush = New-Object System.Drawing.Drawing2D.PathGradientBrush($Path)
    $Brush.CenterColor = $CenterColor
    $Brush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, $CenterColor))
    $Graphics.FillEllipse($Brush, $X, $Y, $Width, $Height)
    $Brush.Dispose()
    $Path.Dispose()
}

function New-GlassWallpaper {
    $Width = 3840
    $Height = 2160
    $Bitmap = New-Object System.Drawing.Bitmap($Width, $Height)
    $Graphics = [System.Drawing.Graphics]::FromImage($Bitmap)
    $Graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $Graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

    $Background = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.Rectangle(0, 0, $Width, $Height)),
        ([System.Drawing.Color]::FromArgb(255, 7, 8, 17)),
        ([System.Drawing.Color]::FromArgb(255, 23, 12, 35)),
        32
    )
    $Graphics.FillRectangle($Background, 0, 0, $Width, $Height)
    $Background.Dispose()

    New-Glow $Graphics 1800 250 2100 1700 ([System.Drawing.Color]::FromArgb(105, 117, 48, 205))
    New-Glow $Graphics 250 1050 1700 1350 ([System.Drawing.Color]::FromArgb(75, 35, 91, 190))
    New-Glow $Graphics 2600 1150 1450 1100 ([System.Drawing.Color]::FromArgb(75, 205, 64, 164))

    # Large translucent glass forms
    $Glass1 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(22, 190, 160, 255))
    $Glass2 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(18, 255, 135, 220))
    $Graphics.FillEllipse($Glass1, 1850, 350, 1450, 1250)
    $Graphics.FillEllipse($Glass2, 2350, 650, 1250, 1050)
    $Glass1.Dispose()
    $Glass2.Dispose()

    $Outline1 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(105, 226, 205, 255), 8)
    $Outline2 = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(90, 255, 170, 231), 5)
    $Graphics.DrawEllipse($Outline1, 1850, 350, 1450, 1250)
    $Graphics.DrawEllipse($Outline2, 2350, 650, 1250, 1050)
    $Outline1.Dispose()
    $Outline2.Dispose()

    # Fine luminous arcs
    $ArcPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(65, 183, 143, 255), 3)
    $Graphics.DrawArc($ArcPen, 1500, 180, 2100, 1700, 205, 115)
    $Graphics.DrawArc($ArcPen, 2050, 450, 1600, 1350, 20, 155)
    $ArcPen.Dispose()

    # Subtle bottom vignette
    $Vignette = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.Rectangle(0, 1550, $Width, 610)),
        ([System.Drawing.Color]::FromArgb(0, 5, 5, 12)),
        ([System.Drawing.Color]::FromArgb(150, 5, 5, 12)),
        [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $Graphics.FillRectangle($Vignette, 0, 1550, $Width, 610)
    $Vignette.Dispose()

    $Path = Join-Path $OutputDir 'Dark-Liquid-Glass-4K.png'
    $Bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $Graphics.Dispose()
    $Bitmap.Dispose()
    return $Path
}

function New-GlassIcon {
    param([string]$Name, [string]$Kind)
    $Size = 256
    $Bitmap = New-Object System.Drawing.Bitmap($Size, $Size)
    $G = [System.Drawing.Graphics]::FromImage($Bitmap)
    $G.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $G.Clear([System.Drawing.Color]::Transparent)

    $Shadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(55, 0, 0, 0))
    $Glass = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.Rectangle(34, 30, 188, 188)),
        ([System.Drawing.Color]::FromArgb(220, 130, 91, 225)),
        ([System.Drawing.Color]::FromArgb(185, 42, 30, 83)),
        45
    )
    $Border = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 224, 207, 255), 5)
    $Highlight = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150, 255, 255, 255), 4)

    $G.FillEllipse($Shadow, 42, 48, 180, 180)
    $G.FillEllipse($Glass, 34, 30, 188, 188)
    $G.DrawEllipse($Border, 34, 30, 188, 188)
    $G.DrawArc($Highlight, 47, 42, 160, 145, 195, 135)

    $WhitePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(245, 245, 241, 255), 10)
    $WhitePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $WhitePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round

    switch ($Kind) {
        'pc' {
            $G.DrawRectangle($WhitePen, 77, 82, 102, 70)
            $G.DrawLine($WhitePen, 128, 153, 128, 174)
            $G.DrawLine($WhitePen, 99, 177, 157, 177)
        }
        'folder' {
            $G.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(220, 210, 178, 255))), 75, 100, 110, 67)
            $G.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 178, 137, 255))), 78, 88, 52, 23)
            $G.DrawRectangle($WhitePen, 75, 100, 110, 67)
        }
        'browser' {
            $G.DrawEllipse($WhitePen, 78, 78, 100, 100)
            $G.DrawLine($WhitePen, 128, 79, 128, 178)
            $G.DrawLine($WhitePen, 79, 128, 177, 128)
            $G.DrawArc($WhitePen, 93, 79, 70, 100, 90, 180)
        }
        'game' {
            $G.DrawRectangle($WhitePen, 83, 104, 90, 52)
            $G.DrawLine($WhitePen, 103, 116, 103, 143)
            $G.DrawLine($WhitePen, 90, 130, 116, 130)
            $G.DrawEllipse($WhitePen, 143, 117, 9, 9)
            $G.DrawEllipse($WhitePen, 157, 133, 9, 9)
        }
        'bin' {
            $G.DrawLine($WhitePen, 91, 95, 165, 95)
            $G.DrawLine($WhitePen, 108, 86, 148, 86)
            $G.DrawLine($WhitePen, 99, 105, 108, 169)
            $G.DrawLine($WhitePen, 157, 105, 148, 169)
            $G.DrawLine($WhitePen, 108, 169, 148, 169)
            $G.DrawLine($WhitePen, 118, 112, 121, 157)
            $G.DrawLine($WhitePen, 138, 112, 135, 157)
        }
    }

    $IconPath = Join-Path $OutputDir ($Name + '.ico')
    $HIcon = $Bitmap.GetHicon()
    $Icon = [System.Drawing.Icon]::FromHandle($HIcon)
    $Stream = [System.IO.File]::Open($IconPath, [System.IO.FileMode]::Create)
    $Icon.Save($Stream)
    $Stream.Dispose()
    $Icon.Dispose()
    [void][WinCustomNativeMethods]::DestroyIcon($HIcon)

    $WhitePen.Dispose()
    $Border.Dispose()
    $Highlight.Dispose()
    $Glass.Dispose()
    $Shadow.Dispose()
    $G.Dispose()
    $Bitmap.Dispose()
}

Write-Host 'Generating 4K wallpaper...' -ForegroundColor Cyan
$Wallpaper = New-GlassWallpaper

Write-Host 'Generating icon pack...' -ForegroundColor Cyan
New-GlassIcon 'This-PC' 'pc'
New-GlassIcon 'Folder' 'folder'
New-GlassIcon 'Browser' 'browser'
New-GlassIcon 'Games' 'game'
New-GlassIcon 'Recycle-Bin' 'bin'

Write-Host 'Applying Dark Liquid Glass settings...' -ForegroundColor Cyan
$Personalize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
New-Item -Path $Personalize -Force | Out-Null
New-ItemProperty -Path $Personalize -Name AppsUseLightTheme -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path $Personalize -Name SystemUsesLightTheme -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path $Personalize -Name EnableTransparency -PropertyType DWord -Value 1 -Force | Out-Null

$Dwm = 'HKCU:\Software\Microsoft\Windows\DWM'
New-Item -Path $Dwm -Force | Out-Null
New-ItemProperty -Path $Dwm -Name ColorizationColor -PropertyType DWord -Value ([Convert]::ToUInt32('C0552B88', 16)) -Force | Out-Null
New-ItemProperty -Path $Dwm -Name ColorizationAfterglow -PropertyType DWord -Value ([Convert]::ToUInt32('C0552B88', 16)) -Force | Out-Null
New-ItemProperty -Path $Dwm -Name AccentColor -PropertyType DWord -Value ([Convert]::ToUInt32('FF9B6CFF', 16)) -Force | Out-Null
New-ItemProperty -Path $Dwm -Name AccentColorInactive -PropertyType DWord -Value ([Convert]::ToUInt32('FF292238', 16)) -Force | Out-Null

$ExplorerAdvanced = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
New-ItemProperty -Path $ExplorerAdvanced -Name TaskbarAl -PropertyType DWord -Value 1 -Force | Out-Null

# Apply wallpaper (SPI_SETDESKWALLPAPER = 20; update profile + broadcast change = 3)
[void][WinCustomNativeMethods]::SystemParametersInfo(20, 0, $Wallpaper, 3)

Write-Host ''
Write-Host 'WinCustom Liquid Glass has been applied.' -ForegroundColor Green
Write-Host "Assets: $OutputDir" -ForegroundColor Gray
Write-Host 'To use the generated icons: right-click a shortcut > Properties > Change Icon.' -ForegroundColor Gray
Write-Host 'For stronger taskbar Acrylic, optionally install TranslucentTB from Microsoft Store.' -ForegroundColor Gray
Write-Host 'Run Restore.ps1 from this repository to restore the saved settings.' -ForegroundColor Yellow

# Add a Start Menu shortcut for the settings center
$ConfigureScript = Join-Path $PSScriptRoot 'Configure.ps1'
if (Test-Path -LiteralPath $ConfigureScript) {
    $StartMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\WinCustom'
    New-Item -ItemType Directory -Force -Path $StartMenuDir | Out-Null
    $ShortcutPath = Join-Path $StartMenuDir 'WinCustom Settings.lnk'
    $Shell = New-Object -ComObject WScript.Shell
    $Shortcut = $Shell.CreateShortcut($ShortcutPath)
    $Shortcut.TargetPath = Join-Path $PSHOME 'powershell.exe'
    $Shortcut.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $ConfigureScript + '"'
    $Shortcut.WorkingDirectory = $PSScriptRoot
    $Shortcut.Description = 'Open WinCustom Liquid Glass settings'
    $Shortcut.Save()
    Write-Host "Start Menu shortcut created: $ShortcutPath" -ForegroundColor Green
} else {
    Write-Warning 'Configure.ps1 was not found. The settings shortcut was not created.'
}
