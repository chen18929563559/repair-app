@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================
echo   汽修会员管家 - 生成扫码下载二维码
echo ============================================
echo.
echo 正在检查 APK 文件...
if not exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo [错误] 还没有 APK 文件！
    echo.
    echo 请先把云端打包下载的 app-release.apk 放到这个文件夹：
    echo   %cd%\build\app\outputs\flutter-apk\
    echo.
    pause
    exit /b 1
)
echo APK 已找到。
echo.
echo 正在生成二维码并启动下载服务器...
echo 生成后会弹出 qrcode.png 图片，请用手机扫描。
echo 注意：这个黑窗口不要关，关了手机就下载不了！
echo.
python tools/make_qr.py
pause
