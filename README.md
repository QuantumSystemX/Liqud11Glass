# WinCustom — Liquid Glass Edition

A lightweight Dark Liquid Glass customization starter for Windows 11.

## Included

- Dark Windows app/system mode.
- Windows transparency effects.
- Violet accent palette.
- Generated 4K dark violet/pink abstract wallpaper.
- Matching ICO icon pack (This PC, folder, browser, games, recycle bin).
- Optional centered taskbar alignment.
- Restore script for the original personalization registry keys and wallpaper.

## Requirements

- Windows 11
- Windows PowerShell 5.1
- Built-in .NET System.Drawing support

## Install

1. Download this repository as a ZIP and extract it.
2. Run `Install.ps1` with Windows PowerShell:
   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
   ```
3. Assets are generated in `%USERPROFILE%\Pictures\WinCustom\LiquidGlass`.
4. Restart Explorer or sign out/in if some shell colors do not refresh immediately.

The script does not patch system files, replace Explorer, or silently install third-party applications.

## Stronger taskbar glass (optional)

Windows 11's built-in transparency is enabled by the installer. For stronger acrylic/blur states, install **TranslucentTB** from Microsoft Store separately and set Desktop and Maximized window states to **Acrylic**. This optional app is not silently installed.

## Icons

The generated ICO files are ready to assign to shortcuts. Right-click a shortcut → Properties → Change Icon.

## Restore

Run:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Restore.ps1
```

The installer saves the original registry keys and wallpaper in the generated assets folder.

## Notes

This is a customization pack, not a replacement Windows shell. The wallpaper is generated locally at 3840×2160; no external image download is required.


## GUI settings app

Run `Configure.ps1` from Windows PowerShell to open the WinCustom settings window:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Configure.ps1
```

The GUI lets you switch light/dark mode, enable Windows transparency, choose an accent color, change taskbar alignment, and select a wallpaper. It saves a one-time backup of the relevant registry keys before applying settings. It does not install TranslucentTB or modify protected Windows system files.
