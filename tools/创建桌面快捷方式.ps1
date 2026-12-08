# 在 Windows 桌面创建「汽修会员管家」快捷方式
# 用法：右键此文件 -> 用 PowerShell 运行；或在 PowerShell 中执行：
#      powershell -ExecutionPolicy Bypass -File "tools\创建桌面快捷方式.ps1"

$projectDir = Split-Path -Parent $PSScriptRoot
$desktop = [Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktop "汽修会员管家.lnk"

# 目标：打开项目文件夹（也可改成指向 APK 或 exe）
$target = $projectDir

$WScriptShell = New-Object -ComObject WScript.Shell
$shortcut = $WScriptShell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $target
$shortcut.Description = "汽修会员管家 - Flutter 源码与打包工具"
$shortcut.IconLocation = "imageres.dll,167"   # 系统图标
$shortcut.Save()

Write-Host "桌面快捷方式已创建：$shortcutPath"
Write-Host "双击即可打开项目文件夹。"
