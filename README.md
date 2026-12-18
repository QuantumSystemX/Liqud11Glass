# WinCustom — Liquid Glass Edition

WinCustom is a Windows 11 customization project. The new desktop application is being rebuilt in **C# / WPF**. The earlier PowerShell version remains in the repository as a legacy fallback; it is no longer the recommended UI.

## New WPF application

Project: `WPF/WinCustom.Wpf/WinCustom.Wpf.csproj`

### Requirements
- Windows 11 x64
- .NET 8 SDK to build (or use the self-contained publish command below)

### Build a standalone x64 application

From the repository root, run:

```powershell
dotnet publish .\WPF\WinCustom.Wpf\WinCustom.Wpf.csproj -c Release -r win-x64 --self-contained true
```

The published files will be placed in:

`WPF/WinCustom.Wpf/bin/Release/net8.0-windows/win-x64/publish/`

### Initial feature set
- Six-section WPF control center: Appearance, Liquid Glass, Taskbar, Explorer, Windows, System.
- Windows light/dark theme and transparency preference.
- Wallpaper selection.
- Taskbar alignment, accent, widgets, Task View and search options.
- File Explorer visibility and start-location preferences.
- JSON settings profiles.
- Registry backup and restore.
- Explorer restart.
- Best-effort DWM Mica backdrop request.

### Important limitations
- DWM Mica is not the same as Acrylic/Blur and is not guaranteed on every Windows build or composition setup.
- Some Windows shell changes require restarting Explorer or signing out.
- The project has been committed as source; it has **not yet been built or runtime-tested on a Windows machine**. Do not treat this initial WPF version as a verified release.

## Legacy PowerShell version

The previous implementation is retained at the repository root:
- `Configure.ps1`
- `Install.ps1`
- `Restore.ps1`

It is preserved for reference and fallback while the WPF app is developed.
