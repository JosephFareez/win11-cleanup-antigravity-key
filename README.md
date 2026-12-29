# Windows 11 Cleanup, Copilot Disable & Antigravity Hardware Key Remap

A lightweight set of PowerShell scripts and setup instructions to:
1. **Clean Windows 11** trash (Recycle Bin), user/system temp files, crash dumps, shader caches, and old Windows Update downloads.
2. **Disable Windows Copilot** (taskbar button, Windows policy, Edge sidebar/Copilot) and **unneeded telemetry / metrics** (Advertising ID, tailored experiences, feedback prompts, diagnostic tasks, and background suggestions).
3. **Remap a laptop's dedicated AI / Mi hardware button** (tested on **Redmi Book Pro 15 2022** via Xiaomi's `MIFS` firmware WMI interface and [Xi Control](https://github.com/Oksion/XiControl)) to launch **Antigravity**.

---

## Original Prompt

This repository was created directly from the following prompt:

> `clean my windows up from trash and temp files and un needed mitrics and turn of copilot also i have a button that calls ai agent an you change it to call antigravity ?`

### Key Discovery (Redmi Book Pro 15 2022)
On the **Redmi Book Pro 15 2022**, the dedicated AI/XiaoAI button does not emit a standard Windows scancode — it talks through Xiaomi's firmware WMI interface (`MICommonInterface` / `MIFS`). Using **Xi Control** (`Oksion.XiControl`), that physical button registers as **`MiClickAction`** (which defaults to toggling Quiet/Balanced performance modes), rather than `AiKeyAction`. Binding `MiClickAction` (as well as `AiKeyAction` and `CopilotKeyAction` for other models) to `"launch"` with `Antigravity.exe` makes the hardware button launch Antigravity directly.

---

## Repository Structure

```text
├── README.md
├── LICENSE
├── examples/
│   └── xicontrol-key-snippet.json   # Reference Xi Control key-binding snippet
└── scripts/
    ├── user-cleanup.ps1             # User-level cleanup, metrics off, hide Copilot button (no admin needed)
    ├── admin-cleanup.ps1            # Optional system-wide cleanup, Copilot & telemetry policies (Admin)
    └── configure-xicontrol.ps1      # Configures Xi Control to launch Antigravity from the AI/Mi key
```

---

## Quick Start

### 1. User-Level Cleanup & Privacy (No Admin Needed)
Empties the Recycle Bin, cleans `%TEMP%`, `CrashDumps`, `D3DSCache`, and `INetCache`, hides the taskbar Copilot button, and disables user-level telemetry/ad tracking:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\user-cleanup.ps1
```

### 2. Optional System-Wide Cleanup & Policies (Run as Administrator)
Cleans `C:\Windows\Temp` and `C:\Windows\SoftwareDistribution\Download`, applies machine-wide Windows & Edge Copilot disable policies, disables `AllowTelemetry`, and disables telemetry services/scheduled tasks:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\admin-cleanup.ps1
```

### 3. Remap the AI / Mi Button to Antigravity (Xiaomi / Redmi Laptops)
1. Install **Xi Control** via `winget`:
   ```powershell
   winget install --id Oksion.XiControl --exact --accept-package-agreements --accept-source-agreements
   ```
2. Launch **XiControl** once from the Start Menu (approve the Administrator prompt) so it creates `%APPDATA%\XiControl\config.json`, then right-click its tray icon and select **Exit**.
3. Run the configuration script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\configure-xicontrol.ps1
   ```
   *(If Antigravity is installed in a custom location, pass `-AntigravityPath "C:\path\to\Antigravity.exe"`.)*
4. Launch **XiControl** again from the Start Menu and enable **Auto-start** from the tray menu. Press your AI/Mi hardware button to open **Antigravity**.

---

## Notes & Safety
* `user-cleanup.ps1` skips files currently in use and does **not** touch browser profiles, passwords, or personal documents.
* `admin-cleanup.ps1` temporarily stops `wuauserv` and `bits` only while clearing old Windows Update downloads, then restarts both services.
* All registry changes are reversible.
