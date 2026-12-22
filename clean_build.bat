@echo off
chcp 65001 >nul
echo ==========================================
echo  清诚家族 - 构建清理工具
echo ==========================================
echo.

:: 清理根目录
echo [1/5] 清理根目录...
if exist "build" rd /s /q "build" 2>nul
if exist ".dart_tool" rd /s /q ".dart_tool" 2>nul
if exist "pubspec.lock" del /f /q "pubspec.lock" 2>nul

:: 清理 packages
echo [2/5] 清理 packages...
for /d %%p in (packages\*) do (
    if exist "%%p\build" rd /s /q "%%p\build" 2>nul
    if exist "%%p\.dart_tool" rd /s /q "%%p\.dart_tool" 2>nul
    if exist "%%p\.flutter-plugins" del /f /q "%%p\.flutter-plugins" 2>nul
    if exist "%%p\.flutter-plugins-dependencies" del /f /q "%%p\.flutter-plugins-dependencies" 2>nul
    if exist "%%p\pubspec.lock" del /f /q "%%p\pubspec.lock" 2>nul
)

:: 清理 apps
echo [3/5] 清理 apps...
for /d %%a in (apps\*) do (
    if exist "%%a\build" rd /s /q "%%a\build" 2>nul
    if exist "%%a\.dart_tool" rd /s /q "%%a\.dart_tool" 2>nul
    if exist "%%a\.flutter-plugins" del /f /q "%%a\.flutter-plugins" 2>nul
    if exist "%%a\.flutter-plugins-dependencies" del /f /q "%%a\.flutter-plugins-dependencies" 2>nul
    if exist "%%a\pubspec.lock" del /f /q "%%a\pubspec.lock" 2>nul

    :: 清理 Android 构建产物
    if exist "%%a\android\.gradle" rd /s /q "%%a\android\.gradle" 2>nul
    if exist "%%a\android\build" rd /s /q "%%a\android\build" 2>nul
    if exist "%%a\android\app\build" rd /s /q "%%a\android\app\build" 2>nul

    :: 清理 iOS 构建产物
    if exist "%%a\ios\Pods" rd /s /q "%%a\ios\Pods" 2>nul
    if exist "%%a\ios\.symlinks" rd /s /q "%%a\ios\.symlinks" 2>nul
    if exist "%%a\ios\Podfile.lock" del /f /q "%%a\ios\Podfile.lock" 2>nul
)

:: 清理 Gradle 缓存（可选）
echo [4/5] 清理 Gradle 缓存...
if exist "%USERPROFILE%\.gradle\caches" (
    echo       跳过 Gradle 缓存（如需清理请手动删除）
)

:: 统计清理结果
echo [5/5] 清理完成！
echo.
echo ==========================================
echo  清理完成！可以重新构建了
echo ==========================================
pause
