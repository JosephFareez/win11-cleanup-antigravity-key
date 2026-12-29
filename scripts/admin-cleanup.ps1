# Run this script as Administrator to finish machine-wide cleanup,
# disable Copilot policies, and turn off Windows telemetry/metrics.
#Requires -RunAsAdministrator

$ErrorActionPreference = 'Continue'
$beforeFree = (Get-PSDrive C).Free

Write-Host "=== 1. Cleaning Windows Temp & Update Download Cache ===" -ForegroundColor Cyan
Get-ChildItem "C:\Windows\Temp" -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "Stopping Windows Update services to clear download cache..."
Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
Stop-Service -Name bits -Force -ErrorAction SilentlyContinue
Get-ChildItem "C:\Windows\SoftwareDistribution\Download" -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
Start-Service -Name wuauserv -ErrorAction SilentlyContinue
Start-Service -Name bits -ErrorAction SilentlyContinue

Write-Host "=== 2. Disabling Copilot Policies (Windows & Edge) ===" -ForegroundColor Cyan
function Set-RegDword($path, $name, $value) {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type DWord -Force
    Write-Host "  Set $path\$name = $value"
}

Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1
Set-RegDword "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1
Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "HubsSidebarEnabled" 0
Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Edge" "CopilotPageContext" 0
Set-RegDword "HKCU:\Software\Policies\Microsoft\Edge" "HubsSidebarEnabled" 0
Set-RegDword "HKCU:\Software\Policies\Microsoft\Edge" "CopilotPageContext" 0

Write-Host "=== 3. Disabling Windows Telemetry & Unneeded Metrics ===" -ForegroundColor Cyan
Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" 0
Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DoNotShowFeedbackNotifications" 1
Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" "DisabledByGroupPolicy" 1
Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" 1
Set-RegDword "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableSoftLanding" 1

$telemetryServices = @("DiagTrack", "dmwappushservice", "wuqisvc")
foreach ($svc in $telemetryServices) {
    if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "  Disabled service: $svc"
    }
}

$telemetryTasks = @(
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "\Microsoft\Windows\Autochk\Proxy",
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
    "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector",
    "\Microsoft\Windows\Feedback\Siuf\DmClient",
    "\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload",
    "\Microsoft\Windows\Windows Error Reporting\QueueReporting",
    "\Microsoft\Windows\Sustainability\SustainabilityTelemetry",
    "\Microsoft\Office\OfficeTelemetryAgentFallBack2016",
    "\Microsoft\Office\OfficeTelemetryAgentLogOn2016"
)
foreach ($task in $telemetryTasks) {
    $split = $task.LastIndexOf('\')
    $tPath = $task.Substring(0, $split + 1)
    $tName = $task.Substring($split + 1)
    if (Get-ScheduledTask -TaskPath $tPath -TaskName $tName -ErrorAction SilentlyContinue) {
        Disable-ScheduledTask -TaskPath $tPath -TaskName $tName -ErrorAction SilentlyContinue | Out-Null
        Write-Host "  Disabled scheduled task: $task"
    }
}

$afterFree = (Get-PSDrive C).Free
$freedMB = ($afterFree - $beforeFree) / 1MB
Write-Host ("`nDone! Freed an additional {0:N2} MB (Free now: {1:N2} GB)." -f $freedMB, ($afterFree / 1GB)) -ForegroundColor Green
Write-Host "Restart Explorer or sign out/in for all Copilot policy changes to take effect." -ForegroundColor Yellow
