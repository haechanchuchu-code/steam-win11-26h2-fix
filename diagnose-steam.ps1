# Read-only diagnostic script for Steam CEF/GPU launch issues on Windows 11
# Does NOT modify any system settings or Steam files.

$ErrorActionPreference = 'SilentlyContinue'
$steamPath = (Get-ItemProperty "HKCU:\Software\Valve\Steam").SteamPath
$os = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"

Write-Host "=== OS Info ===" -ForegroundColor Cyan
Write-Host "$($os.ProductName) | DisplayVersion: $($os.DisplayVersion) | Build: $($os.CurrentBuild).$($os.UBR)"

Write-Host "`n=== Steam Path ===" -ForegroundColor Cyan
Write-Host $(if ($steamPath) { $steamPath } else { "(Not found in HKCU:\Software\Valve\Steam)" })

if ($steamPath) {
    $cefLog = Join-Path $steamPath "logs\cef_log.txt"
    Write-Host "`n=== cef_log.txt (last 20 lines) ===" -ForegroundColor Cyan
    if (Test-Path $cefLog) {
        $tail = Get-Content $cefLog -Tail 20
        $tail | ForEach-Object { Write-Host $_ }
        if ($tail -match "exit_code=-1073741515|GPU process isn't usable") {
            Write-Host "`n[MATCH] Detected CEF GPU process crash loop! Launch Steam with: -no-cef-sandbox -cef-disable-gpu" -ForegroundColor Yellow
        }
    } else {
        Write-Host "(cef_log.txt not found)"
    }
}

Write-Host "`n=== Recent steamwebhelper.exe Crash Events (Event ID 1000) ===" -ForegroundColor Cyan
$events = Get-WinEvent -FilterHashtable @{LogName='Application'; Id=1000} -MaxEvents 20 |
    Where-Object { $_.Message -match "steamwebhelper" } | Select-Object -First 2
if ($events) {
    foreach ($e in $events) {
        Write-Host "Time: $($e.TimeCreated)"
        Write-Host ($e.Message -split "`n" | Select-Object -First 6 | Out-String)
    }
} else {
    Write-Host "(No recent steamwebhelper.exe Event ID 1000 crashes found)"
}
