# Updates Steam shortcuts (Desktop, Public Desktop, Start Menu) to add:
#   -no-cef-sandbox -cef-disable-gpu
# Run in PowerShell (auto-detects Steam install path from registry).

$steamPath = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -ErrorAction SilentlyContinue).SteamPath
if (-not $steamPath) {
    Write-Host "Could not find SteamPath in registry (HKCU:\Software\Valve\Steam)." -ForegroundColor Red
    exit 1
}
$steamDir = $steamPath -replace '/', '\'
$steamExe = Join-Path $steamDir "steam.exe"

if (-not (Test-Path $steamExe)) {
    Write-Host "steam.exe not found at: $steamExe" -ForegroundColor Red
    exit 1
}

# Stop stuck Steam processes
Stop-Process -Name steam, steamwebhelper -Force -ErrorAction SilentlyContinue

$ws = New-Object -ComObject WScript.Shell
$targets = @(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Steam.lnk'),
    'C:\Users\Public\Desktop\Steam.lnk',
    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Steam\Steam.lnk",
    "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Steam\Steam.lnk"
) | Select-Object -Unique

$updated = 0
foreach ($lnk in $targets) {
    if (Test-Path $lnk) {
        try {
            $sc = $ws.CreateShortcut($lnk)
            $sc.TargetPath = $steamExe
            $sc.Arguments = "-no-cef-sandbox -cef-disable-gpu"
            $sc.WorkingDirectory = $steamDir
            $sc.Save()
            Write-Host "Updated: $lnk" -ForegroundColor Green
            $updated++
        } catch {
            Write-Host "Failed (run PowerShell as Administrator): $lnk" -ForegroundColor Yellow
        }
    }
}

if ($updated -gt 0) {
    Write-Host "`nDone! Launching Steam with the fix..." -ForegroundColor Green
    Start-Process $steamExe -ArgumentList @("-no-cef-sandbox", "-cef-disable-gpu") -WorkingDirectory $steamDir
} else {
    Write-Host "`nNo shortcuts were updated. Please run this script as Administrator." -ForegroundColor Yellow
}
