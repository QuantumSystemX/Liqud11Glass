using Microsoft.Win32;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;

namespace WinCustom;

public partial class MainWindow : Window
{
    private readonly string _dataRoot = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyPictures), "WinCustom", "LiquidGlass");
    private readonly string _backupRoot;
    private string? _wallpaper;

    public MainWindow()
    {
        InitializeComponent();
        _backupRoot = Path.Combine(_dataRoot, "Backup");
        Directory.CreateDirectory(_backupRoot);
        Directory.CreateDirectory(Path.Combine(_dataRoot, "Profiles"));
        DataPathLabel.Text = _dataRoot;
        LoadCurrentSettings();
        Loaded += (_, _) => ApplyDwmBackdrop();
    }

    private void Navigate(int index) => Pages.SelectedIndex = index;
    private void NavAppearance_Click(object sender, RoutedEventArgs e) => Navigate(0);
    private void NavGlass_Click(object sender, RoutedEventArgs e) => Navigate(1);
    private void NavTaskbar_Click(object sender, RoutedEventArgs e) => Navigate(2);
    private void NavExplorer_Click(object sender, RoutedEventArgs e) => Navigate(3);
    private void NavWindows_Click(object sender, RoutedEventArgs e) => Navigate(4);
    private void NavSystem_Click(object sender, RoutedEventArgs e) => Navigate(5);

    private void ApplyDwmBackdrop()
    {
        try
        {
            // DWMWA_SYSTEMBACKDROP_TYPE = 38; 2 requests Mica for a main window.
            int backdrop = 2;
            _ = DwmSetWindowAttribute(new System.Windows.Interop.WindowInteropHelper(this).Handle, 38, ref backdrop, sizeof(int));
        }
        catch { /* Older Windows builds may not support this attribute. */ }
    }

    [DllImport("dwmapi.dll", PreserveSig = true)]
    private static extern int DwmSetWindowAttribute(IntPtr hwnd, int attribute, ref int value, int valueSize);

    private void LoadCurrentSettings()
    {
        try
        {
            using var p = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize");
            if (p?.GetValue("AppsUseLightTheme") is int theme) ThemeCombo.SelectedIndex = theme == 1 ? 1 : 0;
            if (p?.GetValue("EnableTransparency") is int transparency) TransparencyCheck.IsChecked = transparency == 1;
            if (p?.GetValue("ColorPrevalence") is int taskbarAccent) TaskbarAccentCheck.IsChecked = taskbarAccent == 1;
            using var a = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced");
            if (a?.GetValue("TaskbarAl") is int align) TaskbarAlignCombo.SelectedIndex = align == 1 ? 0 : 1;
            if (a?.GetValue("HideFileExt") is int ext) ExtensionsCheck.IsChecked = ext == 0;
            if (a?.GetValue("Hidden") is int hidden) HiddenFilesCheck.IsChecked = hidden == 1;
            if (a?.GetValue("ShowSuperHidden") is int protectedFiles) ProtectedFilesCheck.IsChecked = protectedFiles == 1;
            if (a?.GetValue("LaunchTo") is int launch) ExplorerStartCombo.SelectedIndex = launch == 1 ? 1 : 0;
            if (a?.GetValue("TaskbarDa") is int widgets) WidgetsCheck.IsChecked = widgets == 1;
            if (a?.GetValue("ShowTaskViewButton") is int taskView) TaskViewCheck.IsChecked = taskView == 1;
            using var s = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Search");
            if (s?.GetValue("SearchboxTaskbarMode") is int search) SearchModeCombo.SelectedIndex = Math.Clamp(search, 0, 2);
        }
        catch (Exception ex) { StatusText.Text = "Не удалось прочитать часть параметров: " + ex.Message; }
    }

    private void ChooseWallpaper_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFileDialog { Filter = "Изображения|*.png;*.jpg;*.jpeg;*.bmp", Title = "Выбрать обои" };
        if (dialog.ShowDialog() == true) { _wallpaper = dialog.FileName; WallpaperLabel.Text = _wallpaper; StatusText.Text = "Обои выбраны, нажмите «Применить изменения»."; }
    }

    private void Apply_Click(object sender, RoutedEventArgs e)
    {
        try
        {
            CreateBackup();
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "AppsUseLightTheme", ThemeCombo.SelectedIndex == 1 ? 1 : 0);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "SystemUsesLightTheme", ThemeCombo.SelectedIndex == 1 ? 1 : 0);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "EnableTransparency", TransparencyCheck.IsChecked == true ? 1 : 0);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "ColorPrevalence", TaskbarAccentCheck.IsChecked == true ? 1 : 0);
            var accentArgb = AccentCombo.SelectedIndex switch
            {
                1 => unchecked((int)0xFF9B6CFF),
                2 => unchecked((int)0xFFFF78B7),
                3 => unchecked((int)0xFF579BFF),
                _ => unchecked((int)0xFFB58AFF)
            };
            var glassArgb = AccentCombo.SelectedIndex switch
            {
                1 => unchecked((int)0xC09B6CFF),
                2 => unchecked((int)0xC0FF78B7),
                3 => unchecked((int)0xC0579BFF),
                _ => unchecked((int)0xC0B58AFF)
            };
            SetDword(@"Software\Microsoft\Windows\DWM", "AccentColor", accentArgb);
            SetDword(@"Software\Microsoft\Windows\DWM", "ColorizationColor", glassArgb);
            SetDword(@"Software\Microsoft\Windows\DWM", "ColorizationAfterglow", glassArgb);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced", "TaskbarAl", TaskbarAlignCombo.SelectedIndex == 0 ? 1 : 0);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced", "HideFileExt", ExtensionsCheck.IsChecked == true ? 0 : 1);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced", "Hidden", HiddenFilesCheck.IsChecked == true ? 1 : 2);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced", "ShowSuperHidden", ProtectedFilesCheck.IsChecked == true ? 1 : 0);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced", "LaunchTo", ExplorerStartCombo.SelectedIndex == 1 ? 1 : 2);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced", "TaskbarDa", WidgetsCheck.IsChecked == true ? 1 : 0);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced", "ShowTaskViewButton", TaskViewCheck.IsChecked == true ? 1 : 0);
            SetDword(@"Software\Microsoft\Windows\CurrentVersion\Search", "SearchboxTaskbarMode", SearchModeCombo.SelectedIndex);
            if (!string.IsNullOrWhiteSpace(_wallpaper)) SetWallpaper(_wallpaper);
            StatusText.Text = "ПАРАМЕТРЫ ПРИМЕНЕНЫ • ПРИ НЕОБХОДИМОСТИ ПЕРЕЗАПУСТИТЕ ПРОВОДНИК";
            MessageBox.Show("Параметры записаны. Для части изменений может потребоваться перезапуск Проводника или выход из системы.", "WinCustom", MessageBoxButton.OK, MessageBoxImage.Information);
        }
        catch (Exception ex)
        {
            StatusText.Text = "ОШИБКА ПРИМЕНЕНИЯ";
            MessageBox.Show(ex.Message, "WinCustom — ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private static void SetDword(string subKey, string name, int value)
    {
        using var key = Registry.CurrentUser.CreateSubKey(subKey, true) ?? throw new InvalidOperationException("Не удалось открыть раздел реестра: " + subKey);
        key.SetValue(name, value, RegistryValueKind.DWord);
    }

    private void SetWallpaper(string path)
    {
        if (!File.Exists(path)) throw new FileNotFoundException("Файл обоев не найден.", path);
        if (!SystemParametersInfo(20, 0, path, 3)) throw new InvalidOperationException("Windows не приняла путь к обоям.");
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool SystemParametersInfo(uint action, uint param, string fileName, uint flags);

    private void CreateBackup()
    {
        Directory.CreateDirectory(_backupRoot);
        string[] keys =
        [
            @"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize",
            @"Software\Microsoft\Windows\DWM",
            @"Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced",
            @"Software\Microsoft\Windows\CurrentVersion\Search"
        ];
        foreach (var key in keys)
        {
            var file = Path.Combine(_backupRoot, key.Replace('\\', '_') + ".reg");
            if (File.Exists(file)) continue;
            var psi = new ProcessStartInfo("reg.exe", $"export \"HKCU\\{key}\" \"{file}\" /y")
            { UseShellExecute = false, CreateNoWindow = true, RedirectStandardError = true, RedirectStandardOutput = true };
            using var process = Process.Start(psi) ?? throw new InvalidOperationException("Не удалось запустить reg.exe.");
            process.WaitForExit();
            if (process.ExitCode != 0) throw new InvalidOperationException("Не удалось сохранить резервную копию раздела " + key + ": " + process.StandardError.ReadToEnd());
        }
        if (_wallpaper is not null) File.WriteAllText(Path.Combine(_backupRoot, "selected-wallpaper.txt"), _wallpaper);
    }

    private void Backup_Click(object sender, RoutedEventArgs e)
    {
        try { CreateBackup(); MessageBox.Show("Резервная копия сохранена в:\n" + _backupRoot, "WinCustom"); }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка резервного копирования", MessageBoxButton.OK, MessageBoxImage.Error); }
    }

    private void Restore_Click(object sender, RoutedEventArgs e)
    {
        if (MessageBox.Show("Восстановить сохранённые параметры реестра? Это заменит соответствующие текущие значения.", "WinCustom", MessageBoxButton.YesNo, MessageBoxImage.Warning) != MessageBoxResult.Yes) return;
        try
        {
            var files = Directory.GetFiles(_backupRoot, "*.reg");
            if (files.Length == 0) throw new InvalidOperationException("Резервные копии .reg не найдены.");
            foreach (var file in files)
            {
                var psi = new ProcessStartInfo("reg.exe", $"import \"{file}\"")
                { UseShellExecute = false, CreateNoWindow = true, RedirectStandardError = true, RedirectStandardOutput = true };
                using var process = Process.Start(psi) ?? throw new InvalidOperationException("Не удалось запустить reg.exe.");
                process.WaitForExit();
                if (process.ExitCode != 0) throw new InvalidOperationException("Ошибка импорта " + Path.GetFileName(file) + ": " + process.StandardError.ReadToEnd());
            }
            LoadCurrentSettings();
            MessageBox.Show("Сохранённые параметры реестра восстановлены. Перезапустите Проводник или выйдите из системы, если изменения не отобразились.", "WinCustom");
        }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка восстановления", MessageBoxButton.OK, MessageBoxImage.Error); }
    }

    private Profile CaptureProfile() => new()
    {
        Theme = ThemeCombo.SelectedIndex, Accent = AccentCombo.SelectedIndex, Transparency = TransparencyCheck.IsChecked == true,
        TaskbarAccent = TaskbarAccentCheck.IsChecked == true, TaskbarAlign = TaskbarAlignCombo.SelectedIndex,
        Widgets = WidgetsCheck.IsChecked == true, TaskView = TaskViewCheck.IsChecked == true,
        SearchMode = SearchModeCombo.SelectedIndex, Extensions = ExtensionsCheck.IsChecked == true,
        HiddenFiles = HiddenFilesCheck.IsChecked == true, ProtectedFiles = ProtectedFilesCheck.IsChecked == true,
        ExplorerStart = ExplorerStartCombo.SelectedIndex, Wallpaper = _wallpaper
    };

    private void SaveProfile_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new Microsoft.Win32.SaveFileDialog { InitialDirectory = Path.Combine(_dataRoot, "Profiles"), Filter = "Профиль WinCustom (*.json)|*.json", FileName = "My-Profile.json" };
        if (dialog.ShowDialog() != true) return;
        File.WriteAllText(dialog.FileName, JsonSerializer.Serialize(CaptureProfile(), new JsonSerializerOptions { WriteIndented = true }));
        StatusText.Text = "ПРОФИЛЬ СОХРАНЁН";
    }

    private void LoadProfile_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFileDialog { InitialDirectory = Path.Combine(_dataRoot, "Profiles"), Filter = "Профиль WinCustom (*.json)|*.json" };
        if (dialog.ShowDialog() != true) return;
        try
        {
            var profile = JsonSerializer.Deserialize<Profile>(File.ReadAllText(dialog.FileName)) ?? throw new InvalidDataException("Пустой профиль.");
            ThemeCombo.SelectedIndex = Math.Clamp(profile.Theme, 0, 1); AccentCombo.SelectedIndex = Math.Clamp(profile.Accent, 0, 3);
            TransparencyCheck.IsChecked = profile.Transparency; TaskbarAccentCheck.IsChecked = profile.TaskbarAccent;
            TaskbarAlignCombo.SelectedIndex = Math.Clamp(profile.TaskbarAlign, 0, 1);
            WidgetsCheck.IsChecked = profile.Widgets; TaskViewCheck.IsChecked = profile.TaskView;
            SearchModeCombo.SelectedIndex = Math.Clamp(profile.SearchMode, 0, 2);
            ExtensionsCheck.IsChecked = profile.Extensions; HiddenFilesCheck.IsChecked = profile.HiddenFiles;
            ProtectedFilesCheck.IsChecked = profile.ProtectedFiles; ExplorerStartCombo.SelectedIndex = Math.Clamp(profile.ExplorerStart, 0, 1);
            _wallpaper = profile.Wallpaper; WallpaperLabel.Text = _wallpaper ?? "Файл не выбран";
            StatusText.Text = "ПРОФИЛЬ ЗАГРУЖЕН • НАЖМИТЕ «ПРИМЕНИТЬ ИЗМЕНЕНИЯ»";
        }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка профиля", MessageBoxButton.OK, MessageBoxImage.Error); }
    }

    private void RestartExplorer_Click(object sender, RoutedEventArgs e)
    {
        if (MessageBox.Show("Открытые окна Проводника закроются. Продолжить?", "WinCustom", MessageBoxButton.YesNo, MessageBoxImage.Warning) != MessageBoxResult.Yes) return;
        try
        {
            foreach (var p in Process.GetProcessesByName("explorer")) p.Kill();
            Process.Start(new ProcessStartInfo("explorer.exe") { UseShellExecute = true });
            StatusText.Text = "ПРОВОДНИК ПЕРЕЗАПУЩЕН";
        }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error); }
    }

    private void Cancel_Click(object sender, RoutedEventArgs e) => LoadCurrentSettings();

    private sealed class Profile
    {
        public int Theme { get; set; }
        public int Accent { get; set; }
        public bool Transparency { get; set; } = true;
        public bool TaskbarAccent { get; set; } = true;
        public int TaskbarAlign { get; set; }
        public bool Widgets { get; set; } = true;
        public bool TaskView { get; set; } = true;
        public int SearchMode { get; set; } = 1;
        public bool Extensions { get; set; } = true;
        public bool HiddenFiles { get; set; }
        public bool ProtectedFiles { get; set; }
        public int ExplorerStart { get; set; } = 1;
        public string? Wallpaper { get; set; }
    }
}
