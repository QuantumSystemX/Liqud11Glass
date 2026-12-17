# WinCustom — Liquid Glass Edition | Windows PowerShell 5.1
# Native Windows settings only. Built-in transparency is not equivalent to Acrylic/Blur.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$script:Root=Split-Path -Parent $MyInvocation.MyCommand.Path
$script:Data=Join-Path $env:USERPROFILE 'Pictures\WinCustom\LiquidGlass'
$script:Backup=Join-Path $script:Data 'Backup'
$script:Profiles=Join-Path $script:Data 'Profiles'
$script:Log=Join-Path $script:Data 'WinCustom.log'
New-Item -ItemType Directory -Force -Path $script:Data,$script:Backup,$script:Profiles|Out-Null
$script:Accent=[Drawing.Color]::FromArgb(155,108,255)
$script:Wallpaper=$null
$script:C=@{}
$script:Text=[Drawing.Color]::FromArgb(244,239,252)
$script:Muted=[Drawing.Color]::FromArgb(164,151,190)
$script:Card=[Drawing.Color]::FromArgb(39,32,57)

function Log([string]$s){Add-Content -LiteralPath $script:Log -Value ('[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'),$s) -Encoding UTF8}
function Label($p,[string]$t,[int]$x,[int]$y,[int]$w=700,[int]$h=28,[int]$z=10,[bool]$bold=$false){
 $o=New-Object Windows.Forms.Label;$o.Text=$t;$o.Location=New-Object Drawing.Point($x,$y);$o.Size=New-Object Drawing.Size($w,$h);$o.ForeColor=$script:Text
 $f=[Drawing.FontStyle]::Regular;if($bold){$f=[Drawing.FontStyle]::Bold};$o.Font=New-Object Drawing.Font('Segoe UI',$z,$f);$p.Controls.Add($o);return $o
}
function Check($p,[string]$key,[string]$t,[int]$x,[int]$y,[bool]$v=$false){
 $o=New-Object Windows.Forms.CheckBox;$o.Text=$t;$o.Location=New-Object Drawing.Point($x,$y);$o.Size=New-Object Drawing.Size(520,30);$o.Checked=$v;$o.ForeColor=$script:Text;$o.BackColor=[Drawing.Color]::Transparent;$p.Controls.Add($o);$script:C[$key]=$o;return $o
}
function Combo($p,[string]$key,[string]$t,[string[]]$items,[int]$x,[int]$y,[int]$selected=0){
 [void](Label $p $t $x $y 360 25)
 $o=New-Object Windows.Forms.ComboBox;$o.DropDownStyle='DropDownList';[void]$o.Items.AddRange($items);$o.Location=New-Object Drawing.Point($x,$y+28);$o.Size=New-Object Drawing.Size(280,32);$o.BackColor=$script:Card;$o.ForeColor=$script:Text
 $o.SelectedIndex=[Math]::Max(0,[Math]::Min($selected,$items.Count-1));$p.Controls.Add($o);$script:C[$key]=$o;return $o
}
function Button($p,[string]$t,[int]$x,[int]$y,[int]$w,[scriptblock]$action,[bool]$primary=$false){
 $o=New-Object Windows.Forms.Button;$o.Text=$t;$o.Location=New-Object Drawing.Point($x,$y);$o.Size=New-Object Drawing.Size($w,42);$o.FlatStyle='Flat';$o.FlatAppearance.BorderSize=1;$o.FlatAppearance.BorderColor=[Drawing.Color]::FromArgb(91,72,126);$o.BackColor=if($primary){$script:Accent}else{$script:Card};$o.ForeColor=[Drawing.Color]::White;$o.Cursor=[Windows.Forms.Cursors]::Hand;$o.Add_MouseEnter({param($sender,$eventArgs) $sender.BackColor=[Drawing.Color]::FromArgb(77,57,111)});$o.Add_MouseLeave({param($sender,$eventArgs) $sender.BackColor=$script:Card});$o.Add_Click($action);$p.Controls.Add($o);return $o
}
function Section($p,[string]$t,[int]$y){[void](Label $p $t 32 $y 800 34 15 $true);$l=New-Object Windows.Forms.Panel;$l.Location=New-Object Drawing.Point(32,$y+38);$l.Size=New-Object Drawing.Size(900,1);$l.BackColor=[Drawing.Color]::FromArgb(78,66,103);$p.Controls.Add($l)}
function Backup-Settings {
 $keys=@('HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize','HKCU\Software\Microsoft\Windows\DWM','HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced','HKCU\Software\Microsoft\Windows\CurrentVersion\Search')
 foreach($k in $keys){$f=Join-Path $script:Backup (($k -replace '[\\:]','_')+'.reg');if(-not(Test-Path $f)){& reg.exe export $k $f /y 2>$null|Out-Null}}
 $wall=(Get-ItemProperty 'HKCU:\Control Panel\Desktop' -Name Wallpaper -ErrorAction SilentlyContinue).Wallpaper
 if($wall){Set-Content (Join-Path $script:Backup 'original-wallpaper.txt') $wall -Encoding UTF8}
 Log 'Backup created or verified.'
}
function Dword([string]$path,[string]$name,[uint32]$value){if(-not(Test-Path $path)){New-Item $path -Force|Out-Null};New-ItemProperty $path $name -PropertyType DWord -Value $value -Force|Out-Null}
function Apply-Settings {
 Backup-Settings
 $p='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize';$d='HKCU:\Software\Microsoft\Windows\DWM';$a='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced';$s='HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'
 $mode=[uint32]$script:C.Theme.SelectedIndex
 Dword $p 'AppsUseLightTheme' $mode;Dword $p 'SystemUsesLightTheme' $mode
 Dword $p 'EnableTransparency' ([uint32]([int]$script:C.Transparency.Checked))
 Dword $p 'ColorPrevalence' ([uint32]([int]$script:C.TaskbarAccent.Checked))
 Dword $a 'TaskbarAl' ([uint32]$script:C.TaskbarAlign.SelectedIndex)
 Dword $a 'HideFileExt' ([uint32]([int](-not $script:C.ShowExtensions.Checked)))
 $hiddenMode=2;if($script:C.ShowHidden.Checked){$hiddenMode=1};Dword $a 'Hidden' ([uint32]$hiddenMode)
 Dword $a 'ShowSuperHidden' ([uint32]([int]$script:C.ShowProtected.Checked))
 Dword $a 'LaunchTo' ([uint32]($script:C.ExplorerStart.SelectedIndex+1))
 Dword $a 'TaskbarDa' ([uint32]([int](-not $script:C.Widgets.Checked)))
 Dword $a 'ShowTaskViewButton' ([uint32]([int]$script:C.TaskView.Checked))
 Dword $s 'SearchboxTaskbarMode' ([uint32]$script:C.SearchMode.SelectedIndex)
 $rgb=('{0:X2}{1:X2}{2:X2}' -f $script:Accent.R,$script:Accent.G,$script:Accent.B)
 $accent=[Convert]::ToUInt32(('FF'+$rgb),16);$glass=[Convert]::ToUInt32(('C0'+$rgb),16)
 Dword $d 'AccentColor' $accent;Dword $d 'ColorizationColor' $glass;Dword $d 'ColorizationAfterglow' $glass
 if($script:Wallpaper -and (Test-Path -LiteralPath $script:Wallpaper)){
  if(-not('WinCustomWallpaperApi' -as [type])){
   $wallpaperSource = @'
using System.Runtime.InteropServices;
public static class WinCustomWallpaperApi {
 [DllImport("user32.dll", CharSet=CharSet.Auto)]
 public static extern bool SystemParametersInfo(int action, int param, string fileName, int flags);
}
'@
   Add-Type -TypeDefinition $wallpaperSource
  }
  [void][WinCustomWallpaperApi]::SystemParametersInfo(20,0,$script:Wallpaper,3)
 }
 Log 'Settings applied.';[void][Windows.Forms.MessageBox]::Show('Настройки записаны. Для части изменений может потребоваться перезапуск Проводника или выход из системы.','WinCustom')
}
function Restart-Explorer {
 if([Windows.Forms.MessageBox]::Show('Открытые окна Проводника закроются. Продолжить?','WinCustom','YesNo','Warning') -eq 'Yes'){
  Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue;Start-Sleep 2;Start-Process explorer.exe;Log 'Explorer restarted.'
 }
}
function Profile-Data {
 return @{Theme=$script:C.Theme.SelectedIndex;Transparency=$script:C.Transparency.Checked;TaskbarAccent=$script:C.TaskbarAccent.Checked;TaskbarAlign=$script:C.TaskbarAlign.SelectedIndex;ShowExtensions=$script:C.ShowExtensions.Checked;ShowHidden=$script:C.ShowHidden.Checked;ShowProtected=$script:C.ShowProtected.Checked;ExplorerStart=$script:C.ExplorerStart.SelectedIndex;Widgets=$script:C.Widgets.Checked;TaskView=$script:C.TaskView.Checked;SearchMode=$script:C.SearchMode.SelectedIndex;Accent=('#{0:X2}{1:X2}{2:X2}' -f $script:Accent.R,$script:Accent.G,$script:Accent.B);Wallpaper=$script:Wallpaper}
}
function Load-Profile($v){
 foreach($k in @('Theme','TaskbarAlign','ExplorerStart','SearchMode')){$prop=$v.PSObject.Properties[$k];if($null -ne $prop){$script:C[$k].SelectedIndex=[Math]::Max(0,[Math]::Min([int]$prop.Value,$script:C[$k].Items.Count-1))}}
 foreach($k in @('Transparency','TaskbarAccent','ShowExtensions','ShowHidden','ShowProtected','Widgets','TaskView')){$prop=$v.PSObject.Properties[$k];if($null -ne $prop){$script:C[$k].Checked=[bool]$prop.Value}}
 if($v.Accent -match '^#?[0-9A-Fa-f]{6}$'){$h=([string]$v.Accent).TrimStart('#');$script:Accent=[Drawing.Color]::FromArgb([Convert]::ToInt32($h.Substring(0,2),16),[Convert]::ToInt32($h.Substring(2,2),16),[Convert]::ToInt32($h.Substring(4,2),16));$script:ColorBox.BackColor=$script:Accent;$script:ColorText.Text='#'+$h.ToUpper()}
 $script:Wallpaper=$v.Wallpaper;if($script:Wallpaper){$script:WallText.Text=[IO.Path]::GetFileName($script:Wallpaper)}
}

$form=New-Object Windows.Forms.Form;$form.Text='WinCustom — Liquid Glass Edition';$form.WindowState='Maximized';$form.MinimumSize=New-Object Drawing.Size(900,650);$form.BackColor=[Drawing.Color]::FromArgb(15,13,23);$form.ForeColor=$script:Text;$form.Font=New-Object Drawing.Font('Segoe UI',10)
$head=New-Object Windows.Forms.Panel;$head.Dock='Top';$head.Height=112;$head.BackColor=[Drawing.Color]::FromArgb(22,18,34);$form.Controls.Add($head)
$logo=Label $head 'WINCUSTOM' 30 14 500 52 25 $true;$logo.ForeColor=[Drawing.Color]::FromArgb(197,157,255)
[void](Label $head 'LIQUID GLASS EDITION  /  WINDOWS 11 CONTROL CENTER' 36 70 700 24 9)
$script:Status=Label $head 'READY  •  LOCAL SETTINGS' 760 48 330 26 9 $true;$script:Status.ForeColor=[Drawing.Color]::FromArgb(190,150,255)
$form.Add_Shown({
 try {
  if(-not('WinCustomDwmBackdrop' -as [type])) {
   $dwmSource = @'
using System;
using System.Runtime.InteropServices;
public static class WinCustomDwmBackdrop {
 [DllImport("dwmapi.dll")]
 public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attribute, ref int value, int size);
}
'@
   Add-Type -TypeDefinition $dwmSource
  }
  [int]$dark=1;[int]$backdrop=3;[int]$corner=2
  [void][WinCustomDwmBackdrop]::DwmSetWindowAttribute($form.Handle,20,[ref]$dark,4)
  [void][WinCustomDwmBackdrop]::DwmSetWindowAttribute($form.Handle,38,[ref]$backdrop,4)
  [void][WinCustomDwmBackdrop]::DwmSetWindowAttribute($form.Handle,33,[ref]$corner,4)
  Log 'Windows DWM system backdrop requested.'
 } catch { Log ('DWM backdrop unavailable: '+$_.Exception.Message) }
})
$tabs=New-Object Windows.Forms.TabControl;$tabs.Dock='Fill';$tabs.Font=New-Object Drawing.Font('Segoe UI',10,[Drawing.FontStyle]::Bold)
$tabs.DrawMode='OwnerDrawFixed';$tabs.SizeMode='Fixed';$tabs.ItemSize=New-Object Drawing.Size(142,42)
$tabs.Add_DrawItem({
 param($sender,$e)
 $g=$e.Graphics;$r=$e.Bounds;$idx=$e.Index;$isSelected=($idx -eq $tabs.SelectedIndex)
 $bg=if($isSelected){[Drawing.Color]::FromArgb(65,48,91)}else{[Drawing.Color]::FromArgb(25,21,38)}
 $b=New-Object Drawing.SolidBrush($bg);$g.FillRectangle($b,$r);$b.Dispose()
 $fg=if($isSelected){[Drawing.Color]::FromArgb(232,215,255)}else{[Drawing.Color]::FromArgb(164,151,190)}
 $tb=New-Object Drawing.SolidBrush($fg);$sf=New-Object Drawing.StringFormat;$sf.Alignment=[Drawing.StringAlignment]::Center;$sf.LineAlignment=[Drawing.StringAlignment]::Center
 $g.DrawString($tabs.TabPages[$idx].Text,$tabs.Font,$tb,$r,$sf);$tb.Dispose();$sf.Dispose()
 if($isSelected){$pen=New-Object Drawing.Pen($script:Accent,3);$g.DrawLine($pen,$r.Left+18,$r.Bottom-2,$r.Right-18,$r.Bottom-2);$pen.Dispose()}
})
$form.Controls.Add($tabs)
function Page([string]$name){$p=New-Object Windows.Forms.TabPage;$p.Text=$name;$p.BackColor=[Drawing.Color]::FromArgb(19,16,29);$p.AutoScroll=$true;[void]$tabs.TabPages.Add($p);return $p}

# Appearance
$p=Page 'Appearance';[void](Label $p 'Appearance' 30 24 600 42 23 $true);[void](Label $p 'Настрой внешний вид рабочего стола и общий цвет интерфейса.' 32 70 760 28)
Section $p 'Theme' 125;Combo $p 'Theme' 'Режим Windows и приложений' @('Тёмный','Светлый') 40 180|Out-Null
Section $p 'Accent color' 280
$script:ColorBox=New-Object Windows.Forms.Panel;$script:ColorBox.Location=New-Object Drawing.Point(42,340);$script:ColorBox.Size=New-Object Drawing.Size(54,42);$script:ColorBox.BackColor=$script:Accent;$p.Controls.Add($script:ColorBox)
$script:ColorText=Label $p '#9B6CFF' 112 345 140 30 11 $true
Button $p 'Выбрать цвет' 270 338 160 { $d=New-Object Windows.Forms.ColorDialog;$d.Color=$script:Accent;$d.FullOpen=$true;if($d.ShowDialog() -eq 'OK'){$script:Accent=$d.Color;$script:ColorBox.BackColor=$d.Color;$script:ColorText.Text=('#{0:X2}{1:X2}{2:X2}' -f $d.Color.R,$d.Color.G,$d.Color.B)} }|Out-Null
Section $p 'Desktop wallpaper' 425
$script:WallText=Label $p 'Текущие обои без изменений' 42 485 430 28
Button $p 'Выбрать изображение' 42 525 210 { $d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='Изображения|*.png;*.jpg;*.jpeg;*.bmp';if($d.ShowDialog() -eq 'OK'){$script:Wallpaper=$d.FileName;$script:WallText.Text=[IO.Path]::GetFileName($d.FileName)} }|Out-Null

# Liquid Glass
$p=Page 'Liquid Glass';[void](Label $p 'Liquid Glass' 30 24 600 42 23 $true);[void](Label $p 'Управление доступными системными эффектами прозрачности.' 32 70 760 28)
Section $p 'Transparency' 125;Check $p 'Transparency' 'Включить штатную прозрачность Windows' 42 185 $true|Out-Null
[void](Label $p 'Это системная прозрачность Windows, а не полноценное размытие Acrylic/Blur.' 42 230 900 48)
Section $p 'Glass preview' 305
$glass=New-Object Windows.Forms.Panel;$glass.Location=New-Object Drawing.Point(42,365);$glass.Size=New-Object Drawing.Size(480,160);$glass.BackColor=[Drawing.Color]::FromArgb(55,85,62,120);$glass.BorderStyle='FixedSingle';$p.Controls.Add($glass)
[void](Label $glass 'WINCUSTOM  /  GLASS SURFACE' 22 22 420 30 14 $true);[void](Label $glass 'Визуальный макет интерфейса, не реальное размытие рабочего стола.' 22 70 430 48 9)
Button $p 'Информация об Acrylic/Blur' 42 560 250 { [void][Windows.Forms.MessageBox]::Show('Для Acrylic/Blur панели задач нужен отдельный совместимый компонент, например TranslucentTB. WinCustom не устанавливает его автоматически.','Liquid Glass') }|Out-Null

# Taskbar
$p=Page 'Taskbar';[void](Label $p 'Taskbar' 30 24 600 42 23 $true);Section $p 'Layout' 110
Combo $p 'TaskbarAlign' 'Выравнивание значков' @('По центру','Слева') 40 165|Out-Null
Check $p 'TaskbarAccent' 'Показывать цвет акцента на панели задач' 40 255 $true|Out-Null
Section $p 'Taskbar elements' 325
Combo $p 'SearchMode' 'Поиск на панели задач' @('Скрыть','Только значок','Поле поиска') 40 380 1|Out-Null
Check $p 'Widgets' 'Показывать виджеты' 40 475 $true|Out-Null
Check $p 'TaskView' 'Показывать кнопку представления задач' 40 520 $true|Out-Null

# Explorer
$p=Page 'Explorer';[void](Label $p 'File Explorer' 30 24 600 42 23 $true);Section $p 'Files and folders' 110
Check $p 'ShowExtensions' 'Показывать расширения файлов' 40 165 $true|Out-Null
Check $p 'ShowHidden' 'Показывать скрытые файлы и папки' 40 210|Out-Null
Check $p 'ShowProtected' 'Показывать защищённые системные файлы' 40 255|Out-Null
Combo $p 'ExplorerStart' 'Открывать Проводник в' @('Главная / Быстрый доступ','Этот компьютер') 40 335|Out-Null
[void](Label $p 'Защищённые системные файлы обычно лучше оставлять скрытыми.' 40 425 760 30 9)

# Windows
$p=Page 'Windows';[void](Label $p 'Windows' 30 24 600 42 23 $true);Section $p 'System appearance' 110
[void](Label $p 'Тема, прозрачность и цвет акцента настраиваются во вкладках Appearance и Liquid Glass.' 40 165 900 45)
[void](Label $p 'WinCustom изменяет пользовательские параметры Windows через реестр и штатные API.' 40 220 900 45)
[void](Label $p 'Защищённые системные файлы и компоненты Windows не изменяются.' 40 275 900 35)
Section $p 'Refresh' 350;Button $p 'Перезапустить Проводник' 40 410 230 {if([Windows.Forms.MessageBox]::Show('Открытые окна Проводника закроются. Продолжить?','WinCustom','YesNo','Warning') -eq 'Yes'){Stop-Process explorer -Force -ErrorAction SilentlyContinue;Start-Sleep 2;Start-Process explorer.exe;Log 'Explorer restarted.'}}|Out-Null

# System
$p=Page 'System';[void](Label $p 'System tools' 30 24 600 42 23 $true);Section $p 'Profiles' 110
Button $p 'Сохранить профиль' 40 165 190 {
 $d=New-Object Windows.Forms.SaveFileDialog;$d.InitialDirectory=$script:Profiles;$d.Filter='WinCustom profile (*.json)|*.json';$d.FileName='My-Profile.json'
 if($d.ShowDialog() -eq 'OK'){(Profile-Data|ConvertTo-Json -Depth 5)|Set-Content -LiteralPath $d.FileName -Encoding UTF8;Log 'Profile saved.'}
}|Out-Null
Button $p 'Загрузить профиль' 250 165 190 {
 $d=New-Object Windows.Forms.OpenFileDialog;$d.InitialDirectory=$script:Profiles;$d.Filter='WinCustom profile (*.json)|*.json'
 if($d.ShowDialog() -eq 'OK'){try{$v=Get-Content -LiteralPath $d.FileName -Raw -Encoding UTF8|ConvertFrom-Json;Load-Profile $v;Log 'Profile loaded.'}catch{[void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'Ошибка')}}
}|Out-Null
Section $p 'Backup and recovery' 250
Button $p 'Создать резервную копию' 40 305 230 {Backup-Settings;[void][Windows.Forms.MessageBox]::Show(('Резервная копия: '+$script:Backup),'WinCustom')}|Out-Null
Button $p 'Открыть восстановление' 290 305 230 {$r=Join-Path $script:Root 'Restore.ps1';if(Test-Path $r){Start-Process powershell.exe -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "'+$r+'"')}else{[void][Windows.Forms.MessageBox]::Show('Restore.ps1 не найден рядом с Configure.ps1.')}}|Out-Null
Section $p 'Diagnostics' 400
Button $p 'Открыть журнал' 40 455 190 {if(Test-Path $script:Log){Start-Process notepad.exe -ArgumentList ('"'+$script:Log+'"')}else{[void][Windows.Forms.MessageBox]::Show('Журнал пока пуст.')}}|Out-Null
[void](Label $p ('Папка данных: '+$script:Data) 40 520 900 28 9)

# Bottom action bar
$foot=New-Object Windows.Forms.Panel;$foot.Dock='Bottom';$foot.Height=76;$foot.BackColor=[Drawing.Color]::FromArgb(24,20,37);$form.Controls.Add($foot)
$apply=New-Object Windows.Forms.Button;$apply.Text='ПРИМЕНИТЬ ИЗМЕНЕНИЯ';$apply.Location=New-Object Drawing.Point(28,15);$apply.Size=New-Object Drawing.Size(245,46);$apply.FlatStyle='Flat';$apply.BackColor=$script:Accent;$apply.ForeColor=[Drawing.Color]::White
$apply.Add_Click({try{Apply-Settings;$script:Status.Text='APPLIED  •  RESTART EXPLORER IF NEEDED'}catch{Log ('ERROR: '+$_.Exception.Message);[void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'WinCustom error','OK','Error')}});$foot.Controls.Add($apply)
$close=New-Object Windows.Forms.Button;$close.Text='ЗАКРЫТЬ';$close.Location=New-Object Drawing.Point(290,15);$close.Size=New-Object Drawing.Size(130,46);$close.FlatStyle='Flat';$close.BackColor=$script:Card;$close.ForeColor=[Drawing.Color]::White;$close.Add_Click({$form.Close()});$foot.Controls.Add($close)
Log 'WinCustom settings center started.'
[void]$form.ShowDialog()
