@echo off
:: Create a System Restore Point now (Windows 10/11)
:: Run as Administrator

net session >nul 2>&1
if %errorLevel% NEQ 0 (
  echo [!] Please right-click this file and choose "Run as administrator".
  pause
  exit /b
)

echo [*] Enabling System Restore (if disabled) on C:...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Enable-ComputerRestore -Drive 'C:\' " 2>nul

echo [*] Creating restore point 'ManualRestorePoint'...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Checkpoint-Computer -Description 'ManualRestorePoint' -RestorePointType 'MODIFY_SETTINGS'"

if %errorlevel% EQU 0 (
  echo [DONE] Restore point created successfully.
) else (
  echo [!] Failed to create restore point. Make sure System Protection is enabled for C:.
)
pause
