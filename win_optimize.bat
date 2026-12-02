@echo off
chcp 65001 >nul
title Windows 10 / 11 Universal Optimizatsiya

:: Administrator huquqini tekshirish
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [XATO] Iltimos, fayl ustiga o'ng tugmani bosib "Run as administrator" ni tanlang!
    pause
    exit /b
)

echo ========================================================
echo   WINDOWS 10 / 11 XAVFSIZ OPTIMIZATSIYA BOSHLANDI...
echo ========================================================

:: 1. Tizim tiklash nuqtasini yaratish (Xavfsizlik uchun)
echo [1/7] Tizim tiklash nuqtasi (Restore Point) yaratilmoqda...
powershell -Command "Checkpoint-Computer -Description 'Pre-Optimization' -RestorePointType 'MODIFY_SETTINGS'" >nul 2>&1

:: 2. Keraksiz fon xizmatlarini (Telemetriya, SysMain, DiagTrack) o'chirish
echo [2/7] Ortiqcha fon xizmatlari to'xtatilmoqda...
for %%S in (
    "DiagTrack"
    "dmwappushservice"
    "SysMain"
    "MapsBroker"
    "WerSvc"
    "RetailDemo"
    "Fax"
) do (
    sc stop "%%~S" >nul 2>&1
    sc config "%%~S" start= disabled >nul 2>&1
)

:: 3. Telemetriya va fonda ilovalar ishlashini Registry orqali cheklash
echo [3/7] Telemetriya va fon ilovalari cheklanmoqda...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BingSearchEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 0 /f >nul

:: 4. Vizual effektlarni tezlikka moslash (Shaffoflik va animatsiyalarni o'chirish)
echo [4/7] Og'ir vizual effektlar va shaffoflik o'chirilmoqda...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Control Panel\Desktop" /v UserPreferencesMask /t REG_BINARY /d 9012038010000000 /f >nul
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d 0 /f >nul

:: 5. Fast Startup (Tez yuklanish) va High Performance quvvat rejimini yoqish
echo [5/7] Quvvat rejimi va tezkor yuklanish sozlanmoqda...
powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 1 /f >nul

:: 6. Keraksiz standart ilovalarni (Bloatware) o'chirish
echo [6/7] Keraksiz standart ilovalar tozalanmoqda...
powershell -NoProfile -Command ^
"$apps = @('*BingNews*','*BingWeather*','*GetHelp*','*Getstarted*','*MicrosoftSolitaireCollection*','*People*','*SkypeApp*','*WindowsFeedbackHub*','*YourPhone*','*ZuneMusic*','*ZuneVideo*','*Clipchamp*','*Teams*'); ^
foreach ($app in $apps) { Get-AppxPackage -Name $app -AllUsers | Remove-AppxPackage -ErrorAction SilentlyContinue }" >nul 2>&1

:: 7. Vaqtinchalik kesh va Temp fayllarni tozalash
echo [7/7] Vaqtinchalik (Temp) fayllar tozalanmoqda...
del /s /f /q "%TEMP%\*.*" >nul 2>&1
for /d %%p in ("%TEMP%\*.*") do rmdir "%%p" /s /q >nul 2>&1
del /s /f /q "C:\Windows\Temp\*.*" >nul 2>&1
for /d %%p in ("C:\Windows\Temp\*.*") do rmdir "%%p" /s /q >nul 2>&1

echo.
echo ========================================================
echo   JARAYON YAKUNLANDI! Kompyuter 1 daqiqadan so'ng
echo   avtomatik qayta yuklanadi (Reboot).
echo ========================================================
shutdown /r /t 60 /c "Windows optimizatsiyasi yakunlandi. Tizim 1 daqiqadan so'ng qayta yuklanadi."
pause