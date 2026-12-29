<#
.SYNOPSIS
    Configures Xi Control (%APPDATA%\XiControl\config.json) so the dedicated
    Mi / AI / Copilot hardware key launches Antigravity.
.NOTES
    Close Xi Control from the system tray before running this script, then
    start Xi Control again from the Start Menu so it loads the updated config.
#>
param(
    [string]$AntigravityPath = "$env:LOCALAPPDATA\Programs\antigravity\Antigravity.exe"
)

$ErrorActionPreference = 'Stop'
$configPath = Join-Path $env:APPDATA "XiControl\config.json"

if (-not (Test-Path $AntigravityPath)) {
    throw "Antigravity executable not found at: $AntigravityPath. Pass -AntigravityPath to specify its location."
}

if (-not (Test-Path $configPath)) {
    throw "Xi Control config not found at: $configPath. Install Xi Control (winget install Oksion.XiControl) and launch it once first."
}

$running = Get-Process -Name "*xicontrol*" -ErrorAction SilentlyContinue
if ($running) {
    Write-Warning "Xi Control is currently running. Exit it from the system tray before/after editing or it may overwrite config.json on exit."
}

$cfg = Get-Content -Path $configPath -Raw | ConvertFrom-Json
$launchCmd = "`"$AntigravityPath`""

$cfg.AutoStart = $true
$cfg.MiClickAction = "launch"
$cfg.MiClickCommand = $launchCmd
$cfg.AiKeyAction = "launch"
$cfg.AiKeyCommand = $launchCmd
$cfg.CopilotKeyAction = "launch"
$cfg.CopilotKeyCommand = $launchCmd

$cfg | ConvertTo-Json -Depth 10 | Set-Content -Path $configPath -Encoding UTF8
Write-Host "Updated $configPath to launch: $AntigravityPath" -ForegroundColor Green
Write-Host "Restart Xi Control from the Start Menu for changes to take effect." -ForegroundColor Yellow
