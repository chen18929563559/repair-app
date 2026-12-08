@echo off
chcp 65001 >nul
echo ============================================
echo   汽修会员管家 - 安卓 APK 一键打包脚本
echo ============================================
echo.

cd /d "%~dp0.."

echo [1/5] 检查 Flutter 环境...
flutter --version >nul 2>nul
if errorlevel 1 (
    echo [错误] 未检测到 Flutter，请先安装 Flutter SDK 并加入 PATH。
    echo 详见《打包与扫码下载指南.md》第一节。
    pause
    exit /b 1
)
echo       Flutter 已就绪。

echo [2/5] 生成 Android 平台目录（如缺失）...
flutter create --platforms=android . >nul 2>nul
echo       完成。

echo [3/5] 获取依赖...
flutter pub get
if errorlevel 1 (
    echo [错误] 依赖获取失败，请检查网络后重试。
    pause
    exit /b 1
)

echo [4/5] 检查 Android SDK...
flutter doctor -v | findstr /i "Android toolchain" >nul
echo       请确认 Android SDK 已安装（flutter doctor 无红叉）。

echo [5/5] 构建 Release APK...
flutter build apk --release --no-tree-shake-icons
if errorlevel 1 (
    echo [错误] 构建失败，请查看上方错误信息。
    pause
    exit /b 1
)

echo.
echo ============================================
echo   打包成功！
echo   APK 位置：build\app\outputs\flutter-apk\app-release.apk
echo ============================================
echo.
echo 接下来可运行 tools\make_qr.py 生成二维码，手机扫码下载。
pause
