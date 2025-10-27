@echo off
:: Interactive menu to choose a restore point and roll back
:: Run as Administrator

net session >nul 2>&1
if %errorLevel% NEQ 0 (
  echo [!] Please right-click this file and choose "Run as administrator".
  pause
  exit /b
)

echo =====================================================
echo   System Restore - Pick a Restore Point
echo =====================================================

:: List restore points with indices
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$rps = Get-ComputerRestorePoint ^| Sort-Object CreationTime -Descending; ^
   if(-not $rps){ Write-Host '[!] No restore points found.'; exit 1 }; ^
   $i=0; $rps ^| ForEach-Object { ^
     '{0,3}.  Seq:{1}  {2:yyyy-MM-dd HH:mm}  {3}' -f $i,$_.SequenceNumber,$_.CreationTime,$_.Description; ^
     $i++ }"

if errorlevel 1 (
  pause
  exit /b
)

set /p CHOICE=Enter the index number to restore to (or press Enter to cancel): 
if "%CHOICE%"=="" (
  echo Cancelled.
  pause
  exit /b
)

echo [*] Starting restore...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$rps = Get-ComputerRestorePoint ^| Sort-Object CreationTime -Descending; ^
   if($rps.Length -le %CHOICE%) { Write-Host '[!] Invalid index.'; exit 1 }; ^
   $rp = $rps[%CHOICE%]; ^
   Write-Host 'Restoring to SequenceNumber' $rp.SequenceNumber ' - ' $rp.Description; ^
   Restore-Computer -RestorePoint $rp.SequenceNumber -Confirm:$false"
if errorlevel 1 (
  echo [!] Restore failed.
  pause
  exit /b
)

echo [DONE] Restore initiated. Windows will reboot to complete the process.
pause
