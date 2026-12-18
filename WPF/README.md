# WinCustom — Liquid Glass Edition (WPF)

Новая реализация WinCustom на C# / WPF находится в `WPF/WinCustom.Wpf`. Старая PowerShell-версия сохранена отдельно и не удаляется.

## Сборка

GitHub Actions собирает один автономный EXE для Windows 11 x64:

- Включает .NET Runtime — отдельно устанавливать .NET или другие компоненты не нужно.
- Single-file publish объединяет приложение и зависимости в один EXE.
- Включено сжатие встроенных сборок, Release-оптимизация и отключение отладочных символов.
- Функциональность и интерфейс приложения не урезаются ради уменьшения размера.

Сборка вручную:

```powershell
dotnet publish .\WPF\WinCustom.Wpf\WinCustom.Wpf.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true -p:DebugType=None -p:DebugSymbols=false -p:Optimize=true -p:PublishReadyToRun=false -o .\artifacts\WinCustom
```

Готовый EXE будет в `artifacts\WinCustom\WinCustom.exe`.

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
