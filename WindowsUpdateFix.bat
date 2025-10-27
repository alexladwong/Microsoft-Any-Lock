@echo off
:: Windows Update Repair - Safe Reset
:: Run this script as Administrator

title Windows Update Repair - Safe Reset

:: Check admin
net session >nul 2>&1
if %errorLevel% NEQ 0 (
  echo.
  echo [!] Please right-click this file and choose "Run as administrator".
  pause
  exit /b
)

echo =====================================================
echo   Windows Update Repair - Safe Reset
echo   This will reset update components and run SFC/DISM
echo =====================================================
echo.

:: Try to create a System Restore Point (may fail if disabled)
echo [*] Creating a system restore point (optional)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Checkpoint-Computer -Description 'Pre-UpdateReset' -RestorePointType 'MODIFY_SETTINGS'" 2>nul

echo [*] Stopping update-related services...
net stop bits >nul 2>&1
net stop wuauserv >nul 2>&1
net stop appidsvc >nul 2>&1
net stop cryptsvc >nul 2>&1
net stop msiserver >nul 2>&1

echo [*] Clearing BITS transfer queue files (if present)...
del /q /f /s "%ALLUSERSPROFILE%\Application Data\Microsoft\Network\Downloader\qmgr*.dat" 2>nul

echo [*] Resetting update caches...
rmdir /s /q "%systemroot%\SoftwareDistribution" 2>nul
rmdir /s /q "%systemroot%\System32\catroot2" 2>nul
mkdir "%systemroot%\SoftwareDistribution" >nul 2>&1
mkdir "%systemroot%\System32\catroot2" >nul 2>&1

echo [*] Resetting service security descriptors (safe defaults)...
sc.exe sdset bits D:(A;;CCLCSWRPWPDTLOCRRC;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;AU)(A;;CCLCSWRPWPDTLOCRRC;;;PU) >nul 2>&1
sc.exe sdset wuauserv D:(A;;CCLCSWRPWPDTLOCRRC;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;AU)(A;;CCLCSWRPWPDTLOCRRC;;;PU) >nul 2>&1

echo [*] Resetting Winsock and WinHTTP proxy...
netsh winsock reset >nul 2>&1
netsh winhttp reset proxy >nul 2>&1

echo [*] Starting services...
net start msiserver >nul 2>&1
net start cryptsvc >nul 2>&1
net start appidsvc >nul 2>&1
net start wuauserv >nul 2>&1
net start bits >nul 2>&1

echo.
echo [*] Running System File Checker (this can take 5-15 minutes)...
sfc /scannow

echo.
echo [*] Repairing Windows image with DISM (this can also take a while)...
DISM /Online /Cleanup-Image /RestoreHealth

echo.
echo [DONE] All steps completed. Please restart your PC, then open Settings > Windows Update and try again.
pause
