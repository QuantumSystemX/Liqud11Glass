# WinCustom Liquid Glass Settings - Windows PowerShell 5.1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$script:Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:Accent = [Drawing.Color]::FromArgb(155,108,255)
$script:Wallpaper = $null
$script:BackupDir = Join-Path $env:USERPROFILE 'Pictures\WinCustom\LiquidGlass\Backup'
New-Item -ItemType Directory -Force -Path $script:BackupDir | Out-Null

function Backup-Once {
  $keys = @('HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize','HKCU\Software\Microsoft\Windows\DWM','HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced')
  foreach($k in $keys) {
    $f = Join-Path $script:BackupDir (($k -replace '[\\:]','_') + '.reg')
    if(-not (Test-Path $f)) { & reg.exe export $k $f /y 2>$null | Out-Null }
  }
}
function Put-Dword([string]$Path,[string]$Name,[uint32]$Value) {
  if(-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
  New-ItemProperty -Path $Path -Name $Name -PropertyType DWord -Value $Value -Force | Out-Null
}
function Apply-Config {
  Backup-Once
  $p='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
  $d='HKCU:\Software\Microsoft\Windows\DWM'
  $a='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
  $mode=[uint32]$theme.SelectedIndex
  Put-Dword $p 'AppsUseLightTheme' $mode
  Put-Dword $p 'SystemUsesLightTheme' $mode
  Put-Dword $p 'EnableTransparency' ([uint32]([int]$glass.Checked))
  Put-Dword $p 'ColorPrevalence' ([uint32]([int]$taskAccent.Checked))
  Put-Dword $a 'TaskbarAl' ([uint32]$align.SelectedIndex)
  $rgb=('{0:X2}{1:X2}{2:X2}' -f $script:Accent.R,$script:Accent.G,$script:Accent.B)
  $accent=[Convert]::ToUInt32(('FF'+$rgb),16)
  $dwm=[Convert]::ToUInt32(('C0'+$rgb),16)
  Put-Dword $p 'AccentColor' $accent
  Put-Dword $d 'AccentColor' $accent
  Put-Dword $d 'ColorizationColor' $dwm
  Put-Dword $d 'ColorizationAfterglow' $dwm
  if($script:Wallpaper -and (Test-Path $script:Wallpaper)) {
    if(-not ('WinCustomWallpaperApi' -as [type])) {
      Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public static class WinCustomWallpaperApi { [DllImport("user32.dll", CharSet=CharSet.Auto)] public static extern bool SystemParametersInfo(int a,int b,string c,int d); }'
    }
    [void][WinCustomWallpaperApi]::SystemParametersInfo(20,0,$script:Wallpaper,3)
  }
  [Windows.Forms.MessageBox]::Show('Настройки применены. Windows может обновить некоторые элементы после перезапуска Проводника.','WinCustom','OK','Information') | Out-Null
}
$form=New-Object Windows.Forms.Form
$form.Text='WinCustom — Liquid Glass Settings'
$form.Size=New-Object Drawing.Size(720,570)
$form.StartPosition='CenterScreen'
$form.BackColor=[Drawing.Color]::FromArgb(17,15,27)
$form.ForeColor=[Drawing.Color]::FromArgb(240,235,250)
$form.Font=New-Object Drawing.Font('Segoe UI',10)
function Label($text,$x,$y,$w=220) {
  $l=New-Object Windows.Forms.Label; $l.Text=$text; $l.Location=New-Object Drawing.Point($x,$y); $l.Size=New-Object Drawing.Size($w,28); $l.ForeColor=[Drawing.Color]::FromArgb(225,215,242); $form.Controls.Add($l)
}
$title=New-Object Windows.Forms.Label
$title.Text='WINCUSTOM'; $title.Font=New-Object Drawing.Font('Segoe UI',22,[Drawing.FontStyle]::Bold)
$title.ForeColor=[Drawing.Color]::FromArgb(190,145,255); $title.Location=New-Object Drawing.Point(28,20); $title.Size=New-Object Drawing.Size(400,42); $form.Controls.Add($title)
Label 'LIQUID GLASS  /  WINDOWS 11' 31 64 400
Label 'Режим оформления' 32 112 180
$theme=New-Object Windows.Forms.ComboBox
$theme.DropDownStyle='DropDownList'; [void]$theme.Items.AddRange(@('Тёмный','Светлый')); $theme.SelectedIndex=0
$theme.Location=New-Object Drawing.Point(235,108); $theme.Size=New-Object Drawing.Size(190,30); $form.Controls.Add($theme)
$glass=New-Object Windows.Forms.CheckBox
$glass.Text='Прозрачность Windows'; $glass.Checked=$true; $glass.Location=New-Object Drawing.Point(32,155); $glass.Size=New-Object Drawing.Size(230,28); $form.Controls.Add($glass)
$taskAccent=New-Object Windows.Forms.CheckBox
$taskAccent.Text='Цвет акцента на панели задач'; $taskAccent.Checked=$true; $taskAccent.Location=New-Object Drawing.Point(280,155); $taskAccent.Size=New-Object Drawing.Size(300,28); $form.Controls.Add($taskAccent)
Label 'Цвет акцента' 32 210
$preview=New-Object Windows.Forms.Panel
$preview.Location=New-Object Drawing.Point(235,205); $preview.Size=New-Object Drawing.Size(42,34); $preview.BackColor=$script:Accent; $form.Controls.Add($preview)
$colorName=New-Object Windows.Forms.Label
$colorName.Text='#9B6CFF'; $colorName.Location=New-Object Drawing.Point(290,209); $colorName.Size=New-Object Drawing.Size(100,28); $form.Controls.Add($colorName)
$pick=New-Object Windows.Forms.Button
$pick.Text='Выбрать цвет'; $pick.Location=New-Object Drawing.Point(420,202); $pick.Size=New-Object Drawing.Size(140,40); $pick.BackColor=[Drawing.Color]::FromArgb(54,39,76); $pick.ForeColor=[Drawing.Color]::White; $form.Controls.Add($pick)
$pick.Add_Click({ $dlg=New-Object Windows.Forms.ColorDialog; $dlg.Color=$script:Accent; $dlg.FullOpen=$true; if($dlg.ShowDialog() -eq 'OK') { $script:Accent=$dlg.Color; $preview.BackColor=$script:Accent; $colorName.Text=('#{0:X2}{1:X2}{2:X2}' -f $script:Accent.R,$script:Accent.G,$script:Accent.B) } })
Label 'Выравнивание панели задач' 32 275 220
$align=New-Object Windows.Forms.ComboBox
$align.DropDownStyle='DropDownList'; [void]$align.Items.AddRange(@('По центру','Слева')); $align.SelectedIndex=0
$align.Location=New-Object Drawing.Point(270,271); $align.Size=New-Object Drawing.Size(190,30); $form.Controls.Add($align)
Label 'Обои рабочего стола' 32 335 220
$wallLabel=New-Object Windows.Forms.Label
$wallLabel.Text='Текущие обои без изменений'; $wallLabel.Location=New-Object Drawing.Point(270,335); $wallLabel.Size=New-Object Drawing.Size(250,28); $form.Controls.Add($wallLabel)
$wallBtn=New-Object Windows.Forms.Button
$wallBtn.Text='Выбрать файл'; $wallBtn.Location=New-Object Drawing.Point(530,328); $wallBtn.Size=New-Object Drawing.Size(130,36); $wallBtn.BackColor=[Drawing.Color]::FromArgb(54,39,76); $wallBtn.ForeColor=[Drawing.Color]::White; $form.Controls.Add($wallBtn)
$wallBtn.Add_Click({ $dlg=New-Object Windows.Forms.OpenFileDialog; $dlg.Filter='Изображения|*.png;*.jpg;*.jpeg;*.bmp'; if($dlg.ShowDialog() -eq 'OK') { $script:Wallpaper=$dlg.FileName; $wallLabel.Text=[IO.Path]::GetFileName($script:Wallpaper) } })
$apply=New-Object Windows.Forms.Button
$apply.Text='ПРИМЕНИТЬ НАСТРОЙКИ'; $apply.Location=New-Object Drawing.Point(32,430); $apply.Size=New-Object Drawing.Size(250,48); $apply.BackColor=[Drawing.Color]::FromArgb(112,72,170); $apply.ForeColor=[Drawing.Color]::White; $form.Controls.Add($apply)
$apply.Add_Click({ try { Apply-Config } catch { [Windows.Forms.MessageBox]::Show($_.Exception.Message,'Ошибка','OK','Error') | Out-Null } })
$restore=New-Object Windows.Forms.Button
$restore.Text='Открыть Restore.ps1'; $restore.Location=New-Object Drawing.Point(430,430); $restore.Size=New-Object Drawing.Size(230,48); $restore.BackColor=[Drawing.Color]::FromArgb(54,39,76); $restore.ForeColor=[Drawing.Color]::White; $form.Controls.Add($restore)
$restore.Add_Click({ $r=Join-Path $script:Root 'Restore.ps1'; if(Test-Path $r) { Start-Process powershell.exe -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "' + $r + '"') } else { [Windows.Forms.MessageBox]::Show('Restore.ps1 не найден рядом с Configure.ps1.','WinCustom') | Out-Null } })
Label 'Примечание: настоящий Acrylic/Blur панели задач требует отдельного инструмента.' 32 500 650
[void]$form.ShowDialog()
