<# 
Restore to a System Restore Point from 2-5 days ago (latest within that window)
Run this script as Administrator in PowerShell.

Usage:
  - Right-click -> Run with PowerShell  (or)
  - From admin PowerShell: powershell -ExecutionPolicy Bypass -File .\restore_2to5_days_ago.ps1
#>

# Ensure script is run as admin
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[!] Please run this script as Administrator." -ForegroundColor Yellow
    pause
    exit 1
}

# Load restore points
try {
    $rps = Get-ComputerRestorePoint | Sort-Object -Property CreationTime -Descending
} catch {
    Write-Host "[!] Could not load restore points. Is System Protection enabled?" -ForegroundColor Red
    exit 1
}

if (-not $rps) {
    Write-Host "[!] No restore points found." -ForegroundColor Yellow
    exit 1
}

$now = Get-Date
$minDate = $now.AddDays(-5)
$maxDate = $now.AddDays(-2)

# Find latest RP between 2 and 5 days back
$target = $rps | Where-Object { $_.CreationTime -ge $minDate -and $_.CreationTime -le $maxDate } | Select-Object -First 1

# Fallbacks if none in window
if (-not $target) {
    # Try any RP older than 5 days (closest)
    $target = $rps | Where-Object { $_.CreationTime -lt $minDate } | Select-Object -First 1
}
if (-not $target) {
    # Try any RP newer than 2 days (closest)
    $target = $rps | Where-Object { $_.CreationTime -gt $maxDate } | Select-Object -First 1
}

if (-not $target) {
    Write-Host "[!] No suitable restore point found within ~10 days of the requested window." -ForegroundColor Yellow
    exit 1
}

Write-Host "Selected restore point:" -ForegroundColor Cyan
$target | Format-List SequenceNumber, Description, CreationTime, RestorePointType

$confirm = Read-Host "Proceed to restore to this point? This will restart your PC (Y/N)"
if ($confirm -notin @('Y','y','Yes','YES')) {
    Write-Host "Cancelled."
    exit 0
}

try {
    Restore-Computer -RestorePoint $target.SequenceNumber -Confirm:$false
    Write-Host "[*] Restore initiated. Windows will reboot to complete the process." -ForegroundColor Green
} catch {
    Write-Host "[!] Restore failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

