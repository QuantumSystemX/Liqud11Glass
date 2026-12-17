# WinCustom — restore saved Windows 11 personalization
$ErrorActionPreference = 'Stop'

$OutputDir = Join-Path $env:USERPROFILE 'Pictures\WinCustom\LiquidGlass'
$BackupDir = Join-Path $OutputDir 'Backup'

if (-not (Test-Path $BackupDir)) {
    Write-Error "Backup folder not found: $BackupDir. Run Install.ps1 first."
    exit 1
}

Write-Host 'Restoring saved registry settings...' -ForegroundColor Cyan
Get-ChildItem -Path $BackupDir -Filter '*.reg' -File | ForEach-Object {
    & reg.exe import $_.FullName | Out-Null
}

$WallpaperFile = Join-Path $BackupDir 'original-wallpaper.txt'
if (Test-Path $WallpaperFile) {
    $OriginalWallpaper = (Get-Content -Path $WallpaperFile -Raw -Encoding UTF8).Trim()
    if ($OriginalWallpaper -and (Test-Path $OriginalWallpaper)) {
        if (-not ('WinCustomNativeMethods' -as [type])) {
            Add-Type -TypeDefinition @'
using System.Runtime.InteropServices;
public static class WinCustomNativeMethods {
    [DllImport("user32.dll", SetLastError=true, CharSet=CharSet.Auto)]
    public static extern bool SystemParametersInfo(int action, int param, string value, int update);
}
'@
        }
        [void][WinCustomNativeMethods]::SystemParametersInfo(20, 0, $OriginalWallpaper, 3)
    }
}

Write-Host 'Original saved settings have been restored.' -ForegroundColor Green
Write-Host 'If some visual elements remain unchanged, restart Windows Explorer or sign out/in.' -ForegroundColor Gray
Write-Host "Generated assets were left in $OutputDir so you can keep or delete them manually." -ForegroundColor Gray
