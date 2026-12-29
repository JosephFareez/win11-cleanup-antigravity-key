# User-level Windows 11 cleanup, Copilot taskbar hide, and privacy/metrics settings.
# Does not require Administrator privileges.

$ErrorActionPreference = 'Continue'
$beforeFree = (Get-PSDrive C).Free

Write-Host "=== 1. Emptying Recycle Bin ===" -ForegroundColor Cyan
try {
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    Write-Host "  Recycle Bin emptied."
} catch {
    Write-Warning "  Recycle Bin cleanup skipped: $_"
}

Write-Host "=== 2. Cleaning User Temp & Caches ===" -ForegroundColor Cyan
$targets = @(
    $env:TEMP,
    "$env:LOCALAPPDATA\CrashDumps",
    "$env:LOCALAPPDATA\D3DSCache",
    "$env:LOCALAPPDATA\Microsoft\Windows\INetCache"
)
foreach ($t in $targets) {
    if (Test-Path $t) {
        $removed = 0
        $skipped = 0
        Get-ChildItem -Path $t -Force -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction Stop
                $removed++
            } catch {
                $skipped++
            }
        }
        Write-Host "  $t -> removed $removed items ($skipped in-use/skipped)"
    }
}

function Set-RegDword($path, $name, $value) {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type DWord -Force
    Write-Host "  Set $path\$name = $value"
}

Write-Host "=== 3. Hiding Copilot Taskbar Button ===" -ForegroundColor Cyan
Set-RegDword "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowCopilotButton" 0

Write-Host "=== 4. Disabling Unneeded User Metrics & Suggestions ===" -ForegroundColor Cyan
Set-RegDword "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" 0
Set-RegDword "HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy" "TailoredExperiencesWithDiagnosticDataEnabled" 0
Set-RegDword "HKCU:\Software\Microsoft\Siuf\Rules" "NumberOfSIUFInPeriod" 0
Set-RegDword "HKCU:\Software\Microsoft\InputPersonalization" "RestrictImplicitInkCollection" 1
Set-RegDword "HKCU:\Software\Microsoft\InputPersonalization" "RestrictImplicitTextCollection" 1
Set-RegDword "HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore" "HarvestContacts" 0
Set-RegDword "HKCU:\Software\Microsoft\Personalization\Settings" "AcceptedPrivacyPolicy" 0
Set-RegDword "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_TrackProgs" 0

$cdm = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
foreach ($name in @(
    "SubscribedContent-338393Enabled",
    "SubscribedContent-353694Enabled",
    "SubscribedContent-353696Enabled",
    "SubscribedContent-338389Enabled",
    "SoftLandingEnabled",
    "SystemPaneSuggestionsEnabled",
    "SilentInstalledAppsEnabled"
)) {
    Set-RegDword $cdm $name 0
}

$afterFree = (Get-PSDrive C).Free
$freedMB = ($afterFree - $beforeFree) / 1MB
Write-Host ("`nDone! Freed {0:N2} MB on C: (Free now: {1:N2} GB)." -f $freedMB, ($afterFree / 1GB)) -ForegroundColor Green
