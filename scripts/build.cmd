@echo off
setlocal

lune run build\Build.luau 2>&1

if %errorlevel% equ 0 (
    echo [!] Build with success, check "dist" folder
) else (
    exit /b 1
)

endlocal