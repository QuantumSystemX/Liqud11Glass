# WinCustom — Liquid Glass Edition (WPF)

Новая реализация WinCustom на C# / WPF находится в `WPF/WinCustom.Wpf`. Старая PowerShell-версия сохранена отдельно и не удаляется.

## Варианты сборки

GitHub Actions публикует два варианта для Windows 11 x64:

- **WinCustom-Compact-Windows-x64** — компактный одиночный EXE. Требует установленный **.NET 8 Desktop Runtime (Windows x64)**.
- **WinCustom-Standalone-Windows-x64** — более крупный одиночный EXE, который включает .NET Runtime и не требует отдельной установки .NET.

Компактная сборка использует single-file publish и сжатие встроенных зависимостей. Сжатие может немного увеличить время запуска.

## Сборка вручную

Компактная версия:

```powershell
dotnet publish .\WPF\WinCustom.Wpf\WinCustom.Wpf.csproj -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true -p:EnableCompressionInSingleFile=true -p:DebugType=None -p:DebugSymbols=false -o .\artifacts\WinCustom-Compact
```

Автономная версия:

```powershell
dotnet publish .\WPF\WinCustom.Wpf\WinCustom.Wpf.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true -p:DebugType=None -p:DebugSymbols=false -o .\artifacts\WinCustom-Standalone
```

## Реализовано в начальном каркасе
- WPF-интерфейс с шестью разделами и тёмной фиолетовой темой.
- Системная тема, прозрачность, обои, выравнивание панели задач, параметры Проводника, виджеты, Task View и поиск.
- JSON-профили.
- Экспорт и импорт резервных копий реестра.
- Перезапуск Проводника.
- Запрос системного DWM backdrop типа Mica для главного окна (best effort).

## Ограничения
Запрос Mica не является гарантией Acrylic/Blur. Визуальный стиль WPF сам по себе не создаёт системное размытие. Функции панели задач и оболочки зависят от сборки Windows и могут требовать перезапуска Проводника или повторного входа. Приложение не требует прав администратора для перечисленных пользовательских настроек.

Перед распространением требуется сборка и проверка на реальной Windows 11.
