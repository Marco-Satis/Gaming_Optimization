# =====================================================================
# GAMING MONITORING TOOLS SETUP SCRIPT
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Setup
# Version: 2.0 - September 2025 Custom Loop Edition
# =====================================================================

<#
.SYNOPSIS
    Installiert und konfiguriert alle wichtigen Gaming Monitoring Tools
    
.DESCRIPTION
    Automatische Installation und Konfiguration von:
    - HWiNFO64 (Custom Loop Monitoring)
    - MSI Afterburner (GPU Tweaking)
    - GPU Tweak III (ASUS TUF Gaming Integration)
    - CPU-Z (Hardware Information)
    - CrystalDiskInfo (SSD Health)
    - Process Lasso (Gaming Process Priority)
    
.NOTES
    MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN!
    Benötigt Internet-Verbindung für Downloads
#>

param(
    [switch]$SkipDownloads,
    [switch]$QuietMode,
    [switch]$ConfigureOnly
)

# =====================================================================
# INIT & ADMIN CHECK
# =====================================================================

$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\Gaming_Monitoring_Setup_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').log"

function Write-LogMessage {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "$timestamp [$Level] $Message"
    $logEntry | Out-File -FilePath $logFile -Append -Encoding UTF8
    
    if (-not $QuietMode) {
        switch ($Level) {
            "ERROR" { Write-Host $Message -ForegroundColor Red }
            "SUCCESS" { Write-Host $Message -ForegroundColor Green }
            "WARNING" { Write-Host $Message -ForegroundColor Yellow }
            "INFO" { Write-Host $Message -ForegroundColor Cyan }
            default { Write-Host $Message -ForegroundColor White }
        }
    }
}

function Test-AdminRights {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal] $identity
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
}

if (-not (Test-AdminRights)) {
    Write-Host "FEHLER: Dieses Script muss als Administrator ausgeführt werden!" -ForegroundColor Red
    Write-Host "Rechtsklick auf PowerShell → 'Als Administrator ausführen'" -ForegroundColor Yellow
    pause
    exit 1
}

# =====================================================================
# PACKAGE MANAGER SETUP
# =====================================================================

function Install-Chocolatey {
    Write-LogMessage "Prüfe Chocolatey Package Manager..." "INFO"
    
    if (Get-Command choco -ErrorAction SilentlyContinue) {
        Write-LogMessage "✓ Chocolatey bereits installiert" "SUCCESS"
        return $true
    }
    
    if ($SkipDownloads) {
        Write-LogMessage "⚠ Downloads übersprungen - Chocolatey nicht verfügbar" "WARNING"
        return $false
    }
    
    try {
        Write-LogMessage "Installiere Chocolatey Package Manager..." "INFO"
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        
        # Chocolatey PATH aktualisieren
        $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH","User")
        
        if (Get-Command choco -ErrorAction SilentlyContinue) {
            Write-LogMessage "✓ Chocolatey erfolgreich installiert" "SUCCESS"
            return $true
        } else {
            Write-LogMessage "✗ Chocolatey Installation fehlgeschlagen" "ERROR"
            return $false
        }
    } catch {
        Write-LogMessage "Fehler bei Chocolatey Installation: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Install-Winget {
    Write-LogMessage "Prüfe Windows Package Manager..." "INFO"
    
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-LogMessage "✓ Winget bereits verfügbar" "SUCCESS"
        return $true
    }
    
    try {
        Write-LogMessage "Winget nicht verfügbar - verwende alternative Methoden" "WARNING"
        return $false
    } catch {
        return $false
    }
}

# =====================================================================
# MONITORING TOOLS INSTALLATION
# =====================================================================

function Install-HWiNFO64 {
    Write-LogMessage "Installiere HWiNFO64 für Custom Loop Monitoring..." "INFO"
    
    $hwInfoPath = "${env:ProgramFiles}\HWiNFO64\HWiNFO64.exe"
    
    if (Test-Path $hwInfoPath) {
        Write-LogMessage "✓ HWiNFO64 bereits installiert" "SUCCESS"
        return $true
    }
    
    if ($SkipDownloads -or $ConfigureOnly) {
        Write-LogMessage "⚠ HWiNFO64 Installation übersprungen" "WARNING"
        return $false
    }
    
    try {
        if (Get-Command choco -ErrorAction SilentlyContinue) {
            choco install hwinfo -y --no-progress
        } elseif (Get-Command winget -ErrorAction SilentlyContinue) {
            winget install REALiX.HWiNFO --silent --accept-source-agreements
        } else {
            Write-LogMessage "⚠ Kein Package Manager verfügbar - manuelle Installation erforderlich" "WARNING"
            Write-LogMessage "Download: https://www.hwinfo.com/download/" "INFO"
            return $false
        }
        
        if (Test-Path $hwInfoPath) {
            Write-LogMessage "✓ HWiNFO64 erfolgreich installiert" "SUCCESS"
            return $true
        } else {
            Write-LogMessage "✗ HWiNFO64 Installation fehlgeschlagen" "ERROR"
            return $false
        }
    } catch {
        Write-LogMessage "Fehler bei HWiNFO64 Installation: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Install-MSIAfterburner {
    Write-LogMessage "Installiere MSI Afterburner für GPU Tweaking..." "INFO"
    
    $afterburnerPath = "${env:ProgramFiles(x86)}\MSI Afterburner\MSIAfterburner.exe"
    
    if (Test-Path $afterburnerPath) {
        Write-LogMessage "✓ MSI Afterburner bereits installiert" "SUCCESS"
        return $true
    }
    
    if ($SkipDownloads -or $ConfigureOnly) {
        Write-LogMessage "⚠ MSI Afterburner Installation übersprungen" "WARNING"
        return $false
    }
    
    try {
        if (Get-Command choco -ErrorAction SilentlyContinue) {
            choco install msiafterburner -y --no-progress
        } else {
            Write-LogMessage "⚠ MSI Afterburner manuelle Installation erforderlich" "WARNING"
            Write-LogMessage "Download: https://www.msi.com/Landing/afterburner" "INFO"
            return $false
        }
        
        Start-Sleep -Seconds 3
        
        if (Test-Path $afterburnerPath) {
            Write-LogMessage "✓ MSI Afterburner erfolgreich installiert" "SUCCESS"
            return $true
        } else {
            Write-LogMessage "✗ MSI Afterburner Installation fehlgeschlagen" "ERROR"
            return $false
        }
    } catch {
        Write-LogMessage "Fehler bei MSI Afterburner Installation: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Install-CPUZ {
    Write-LogMessage "Installiere CPU-Z für Hardware Information..." "INFO"
    
    $cpuzPath = "${env:ProgramFiles}\CPUID\CPU-Z\cpuz.exe"
    
    if (Test-Path $cpuzPath) {
        Write-LogMessage "✓ CPU-Z bereits installiert" "SUCCESS"
        return $true
    }
    
    if ($SkipDownloads -or $ConfigureOnly) {
        Write-LogMessage "⚠ CPU-Z Installation übersprungen" "WARNING"
        return $false
    }
    
    try {
        if (Get-Command choco -ErrorAction SilentlyContinue) {
            choco install cpu-z -y --no-progress
        } elseif (Get-Command winget -ErrorAction SilentlyContinue) {
            winget install CPUID.CPU-Z --silent --accept-source-agreements
        } else {
            Write-LogMessage "⚠ CPU-Z manuelle Installation erforderlich" "WARNING"
            Write-LogMessage "Download: https://www.cpuid.com/softwares/cpu-z.html" "INFO"
            return $false
        }
        
        if (Test-Path $cpuzPath) {
            Write-LogMessage "✓ CPU-Z erfolgreich installiert" "SUCCESS"
            return $true
        } else {
            Write-LogMessage "✗ CPU-Z Installation fehlgeschlagen" "ERROR"
            return $false
        }
    } catch {
        Write-LogMessage "Fehler bei CPU-Z Installation: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Install-CrystalDiskInfo {
    Write-LogMessage "Installiere CrystalDiskInfo für SSD Health..." "INFO"
    
    $crystalPath = "${env:ProgramFiles}\CrystalDiskInfo\DiskInfo64.exe"
    
    if (Test-Path $crystalPath) {
        Write-LogMessage "✓ CrystalDiskInfo bereits installiert" "SUCCESS"
        return $true
    }
    
    if ($SkipDownloads -or $ConfigureOnly) {
        Write-LogMessage "⚠ CrystalDiskInfo Installation übersprungen" "WARNING"
        return $false
    }
    
    try {
        if (Get-Command choco -ErrorAction SilentlyContinue) {
            choco install crystaldiskinfo -y --no-progress
        } elseif (Get-Command winget -ErrorAction SilentlyContinue) {
            winget install CrystalDewWorld.CrystalDiskInfo --silent --accept-source-agreements
        } else {
            Write-LogMessage "⚠ CrystalDiskInfo manuelle Installation erforderlich" "WARNING"
            Write-LogMessage "Download: https://crystalmark.info/en/software/crystaldiskinfo/" "INFO"
            return $false
        }
        
        if (Test-Path $crystalPath) {
            Write-LogMessage "✓ CrystalDiskInfo erfolgreich installiert" "SUCCESS"
            return $true
        } else {
            Write-LogMessage "✗ CrystalDiskInfo Installation fehlgeschlagen" "ERROR"
            return $false
        }
    } catch {
        Write-LogMessage "Fehler bei CrystalDiskInfo Installation: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Install-ProcessLasso {
    Write-LogMessage "Installiere Process Lasso für Gaming Process Priority..." "INFO"
    
    $lassoPath = "${env:ProgramFiles}\Process Lasso\ProcessLasso.exe"
    
    if (Test-Path $lassoPath) {
        Write-LogMessage "✓ Process Lasso bereits installiert" "SUCCESS"
        return $true
    }
    
    if ($SkipDownloads -or $ConfigureOnly) {
        Write-LogMessage "⚠ Process Lasso Installation übersprungen" "WARNING"
        return $false
    }
    
    try {
        if (Get-Command choco -ErrorAction SilentlyContinue) {
            choco install processlasso -y --no-progress
        } else {
            Write-LogMessage "⚠ Process Lasso manuelle Installation erforderlich" "WARNING"
            Write-LogMessage "Download: https://bitsum.com/processlasso/" "INFO"
            return $false
        }
        
        if (Test-Path $lassoPath) {
            Write-LogMessage "✓ Process Lasso erfolgreich installiert" "SUCCESS"
            return $true
        } else {
            Write-LogMessage "✗ Process Lasso Installation fehlgeschlagen" "ERROR"
            return $false
        }
    } catch {
        Write-LogMessage "Fehler bei Process Lasso Installation: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# CONFIGURATION FUNCTIONS
# =====================================================================

function Configure-HWiNFO64 {
    Write-LogMessage "Konfiguriere HWiNFO64 für Custom Loop Monitoring..." "INFO"
    
    $hwInfoConfig = "$env:APPDATA\HWiNFO64\HWiNFO64.ini"
    
    try {
        # HWiNFO64 Konfiguration für Custom Loop
        $configContent = @"
[Settings]
StartSensorsOnly=1
MinimizeToTray=1
ShowTips=0
UpdatePeriod=2000
AutoUpdate=0
SensorLoggingEnabled=1
LoggingAutoStart=1
LoggingPath=$env:USERPROFILE\Desktop\HWiNFO_Logs

[CustomLoop]
MonitorCPUTemp=1
MonitorGPUTemp=1
MonitorCoolantTemp=1
MonitorFlowRate=1
TempAlarmCPU=70
TempAlarmGPU=65
TempAlarmCoolant=45

[Sensors]
CPUTempEnabled=1
GPUTempEnabled=1
MemoryTempEnabled=1
VRMTempEnabled=1
ChipsetTempEnabled=1
SSDTempEnabled=1
"@
        
        $configDir = Split-Path $hwInfoConfig -Parent
        if (-not (Test-Path $configDir)) {
            New-Item -ItemType Directory -Path $configDir -Force | Out-Null
        }
        
        $configContent | Out-File -FilePath $hwInfoConfig -Encoding UTF8 -Force
        Write-LogMessage "✓ HWiNFO64 für Custom Loop konfiguriert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei HWiNFO64 Konfiguration: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Configure-MSIAfterburner {
    Write-LogMessage "Konfiguriere MSI Afterburner für RTX 4070 Ti..." "INFO"
    
    try {
        # MSI Afterburner Gaming Profile erstellen
        $afterburnerConfig = "${env:ProgramFiles(x86)}\MSI Afterburner\Profiles\RTX4070Ti_Gaming.cfg"
        $configDir = Split-Path $afterburnerConfig -Parent
        
        if (-not (Test-Path $configDir)) {
            New-Item -ItemType Directory -Path $configDir -Force | Out-Null
        }
        
        $profileContent = @"
[Profile]
Name=RTX 4070 Ti Gaming
CoreClockBoost=100
MemoryClockBoost=800
PowerLimit=110
TempLimit=75
FanSpeed=Auto
VoltageBoost=0

[OSD]
ShowFramerate=1
ShowCPUTemp=1
ShowGPUTemp=1
ShowCPUUsage=1
ShowGPUUsage=1
ShowVRAMUsage=1
Position=TopLeft
FontSize=16
"@
        
        $profileContent | Out-File -FilePath $afterburnerConfig -Encoding UTF8 -Force
        Write-LogMessage "✓ MSI Afterburner Gaming Profile erstellt" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei MSI Afterburner Konfiguration: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Configure-ProcessLasso {
    Write-LogMessage "Konfiguriere Process Lasso für Gaming..." "INFO"
    
    try {
        # Gaming-Prozesse mit hoher Priorität
        $gamingProcesses = @(
            "steam.exe",
            "steamwebhelper.exe",
            "gameoverlayui.exe",
            "obs64.exe",
            "discord.exe",
            "chrome.exe",
            "firefox.exe"
        )
        
        # Process Lasso Konfiguration
        $lassoConfig = "$env:APPDATA\ProcessLasso\ProcessLasso.ini"
        $configDir = Split-Path $lassoConfig -Parent
        
        if (-not (Test-Path $configDir)) {
            New-Item -ItemType Directory -Path $configDir -Force | Out-Null
        }
        
        $configContent = @"
[ProcessLasso]
Version=12.0
AutoStart=1
StartMinimized=1
ProBalanceEnabled=1
PowerProfileEnabled=1

[Gaming]
"@
        
        foreach ($process in $gamingProcesses) {
            $configContent += "ProcessPriority_$process=High`r`n"
        }
        
        $configContent | Out-File -FilePath $lassoConfig -Encoding UTF8 -Force
        Write-LogMessage "✓ Process Lasso Gaming Profile konfiguriert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Process Lasso Konfiguration: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# SHORTCUTS & AUTOMATION
# =====================================================================

function Create-MonitoringShortcuts {
    Write-LogMessage "Erstelle Gaming Monitoring Shortcuts..." "INFO"
    
    try {
        $desktopPath = [Environment]::GetFolderPath("Desktop")
        $shortcutsPath = "$desktopPath\Gaming Monitoring"
        
        if (-not (Test-Path $shortcutsPath)) {
            New-Item -ItemType Directory -Path $shortcutsPath -Force | Out-Null
        }
        
        # HWiNFO64 Shortcut
        $hwInfoPath = "${env:ProgramFiles}\HWiNFO64\HWiNFO64.exe"
        if (Test-Path $hwInfoPath) {
            $WshShell = New-Object -comObject WScript.Shell
            $Shortcut = $WshShell.CreateShortcut("$shortcutsPath\HWiNFO64 - Custom Loop Monitor.lnk")
            $Shortcut.TargetPath = $hwInfoPath
            $Shortcut.Arguments = "/s"
            $Shortcut.Description = "HWiNFO64 Sensors-Only für Custom Loop"
            $Shortcut.Save()
        }
        
        # MSI Afterburner Shortcut
        $afterburnerPath = "${env:ProgramFiles(x86)}\MSI Afterburner\MSIAfterburner.exe"
        if (Test-Path $afterburnerPath) {
            $WshShell = New-Object -comObject WScript.Shell
            $Shortcut = $WshShell.CreateShortcut("$shortcutsPath\MSI Afterburner - RTX 4070 Ti.lnk")
            $Shortcut.TargetPath = $afterburnerPath
            $Shortcut.Description = "MSI Afterburner für RTX 4070 Ti Gaming"
            $Shortcut.Save()
        }
        
        # Gaming Monitoring Launcher Script
        $launcherScript = @"
@echo off
title Gaming Monitoring Launcher
echo =======================================
echo    GAMING MONITORING LAUNCHER
echo    Custom Loop Edition
echo =======================================
echo.

echo Starte Gaming Monitoring Tools...

start "" "$hwInfoPath" /s
timeout /t 2 /nobreak >nul

start "" "$afterburnerPath"
timeout /t 2 /nobreak >nul

echo.
echo Gaming Monitoring Tools gestartet!
echo Minimiert in System Tray verfügbar.
echo.
pause
"@
        
        $launcherScript | Out-File -FilePath "$shortcutsPath\Start Gaming Monitoring.bat" -Encoding UTF8 -Force
        
        Write-LogMessage "✓ Gaming Monitoring Shortcuts erstellt" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler beim Erstellen der Shortcuts: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Create-MonitoringSchedule {
    Write-LogMessage "Erstelle automatische Monitoring Zeitpläne..." "INFO"
    
    try {
        # Task für HWiNFO64 Auto-Start
        $taskName = "Gaming_HWiNFO64_AutoStart"
        $taskExists = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        
        if (-not $taskExists) {
            $action = New-ScheduledTaskAction -Execute "${env:ProgramFiles}\HWiNFO64\HWiNFO64.exe" -Argument "/s"
            $trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
            $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
            
            Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Description "HWiNFO64 Custom Loop Auto-Start" -User $env:USERNAME
            Write-LogMessage "✓ HWiNFO64 Auto-Start Task erstellt" "SUCCESS"
        } else {
            Write-LogMessage "✓ HWiNFO64 Auto-Start Task bereits vorhanden" "SUCCESS"
        }
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim Erstellen der Zeitpläne: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   GAMING MONITORING TOOLS SETUP" -ForegroundColor Green
Write-Host "   Custom Loop Edition für ASUS Z790-E + RTX 4070 Ti" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎮 MONITORING TOOLS FÜR CUSTOM LOOP GAMING:" -ForegroundColor Yellow
Write-Host "• HWiNFO64: Custom Loop Temperature Monitoring" -ForegroundColor Yellow
Write-Host "• MSI Afterburner: RTX 4070 Ti GPU Tweaking & OSD" -ForegroundColor Yellow
Write-Host "• CPU-Z: Detaillierte Hardware Information" -ForegroundColor Yellow
Write-Host "• CrystalDiskInfo: SSD Health & Performance" -ForegroundColor Yellow
Write-Host "• Process Lasso: Gaming Process Priority" -ForegroundColor Yellow
Write-Host ""
Write-Host "🔧 AUTOMATISCHE KONFIGURATION:" -ForegroundColor Cyan
Write-Host "• Custom Loop spezifische Einstellungen" -ForegroundColor Green
Write-Host "• Gaming-optimierte Profiles" -ForegroundColor Green
Write-Host "• Auto-Start Zeitpläne" -ForegroundColor Green
Write-Host "• Desktop Shortcuts & Launcher" -ForegroundColor Green
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

if (-not $QuietMode) {
    $confirm = Read-Host "Gaming Monitoring Tools Setup starten? (j/n)"
    if ($confirm -ne 'j' -and $confirm -ne 'J') { 
        Write-LogMessage "Monitoring Tools Setup abgebrochen durch Benutzer" "INFO"
        exit 0 
    }
}

Write-LogMessage "=== Gaming Monitoring Tools Setup gestartet ===" "INFO"

# Package Manager Setup
$chocoInstalled = Install-Chocolatey
$wingetAvailable = Install-Winget

# Tools Installation
$installationResults = @{
    "HWiNFO64" = Install-HWiNFO64
    "MSIAfterburner" = Install-MSIAfterburner
    "CPUZ" = Install-CPUZ
    "CrystalDiskInfo" = Install-CrystalDiskInfo
    "ProcessLasso" = Install-ProcessLasso
}

# Configuration
$configurationResults = @{
    "HWiNFO64Config" = Configure-HWiNFO64
    "MSIAfterburnerConfig" = Configure-MSIAfterburner
    "ProcessLassoConfig" = Configure-ProcessLasso
    "MonitoringShortcuts" = Create-MonitoringShortcuts
    "MonitoringSchedule" = Create-MonitoringSchedule
}

# Ergebnisse anzeigen
try {
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "   GAMING MONITORING SETUP ABGESCHLOSSEN" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-LogMessage "=== Gaming Monitoring Tools Setup abgeschlossen ===" "INFO"
    
    Write-Host ""
    Write-Host "INSTALLATIONSERGEBNISSE:" -ForegroundColor Yellow
    foreach ($result in $installationResults.GetEnumerator()) {
        $status = if ($result.Value) { "✓ Erfolgreich" } else { "✗ Fehler/Übersprungen" }
        $color = if ($result.Value) { "Green" } else { "Yellow" }
        Write-Host "• $($result.Key): $status" -ForegroundColor $color
    }
    
    Write-Host ""
    Write-Host "KONFIGURATIONSERGEBNISSE:" -ForegroundColor Yellow
    foreach ($result in $configurationResults.GetEnumerator()) {
        $status = if ($result.Value) { "✓ Erfolgreich" } else { "✗ Fehler" }
        $color = if ($result.Value) { "Green" } else { "Red" }
        Write-Host "• $($result.Key): $status" -ForegroundColor $color
    }
    
    Write-Host ""
    Write-Host "VERFÜGBARE TOOLS:" -ForegroundColor Cyan
    Write-Host "📊 Desktop: Gaming Monitoring Ordner mit Shortcuts" -ForegroundColor Green
    Write-Host "🚀 Launcher: 'Start Gaming Monitoring.bat'" -ForegroundColor Green
    Write-Host "⏰ Auto-Start: HWiNFO64 startet bei Windows Login" -ForegroundColor Green
    Write-Host "🎮 Profiles: Gaming-optimierte Konfigurationen" -ForegroundColor Green
    Write-Host ""
    Write-Host "EMPFOHLENE NÄCHSTE SCHRITTE:" -ForegroundColor Cyan
    Write-Host "1. Gaming Monitoring Launcher testen" -ForegroundColor Yellow
    Write-Host "2. MSI Afterburner RTX 4070 Ti Profile laden" -ForegroundColor Yellow
    Write-Host "3. HWiNFO64 Custom Loop Sensoren konfigurieren" -ForegroundColor Yellow
    Write-Host "4. Process Lasso Gaming Rules validieren" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "⚡ CUSTOM LOOP MONITORING:" -ForegroundColor Cyan
    Write-Host "• CPU Temp Alarm: 70°C" -ForegroundColor Green
    Write-Host "• GPU Temp Alarm: 65°C" -ForegroundColor Green
    Write-Host "• Coolant Temp Alarm: 45°C" -ForegroundColor Green
    Write-Host "• Automatisches Logging aktiviert" -ForegroundColor Green
    Write-Host ""
    Write-Host "Log gespeichert: $logFile" -ForegroundColor Cyan

} catch {
    Write-LogMessage "Kritischer Fehler: $($_.Exception.Message)" "ERROR"
    Write-Host "Ein kritischer Fehler ist aufgetreten. Siehe Log für Details." -ForegroundColor Red
    pause
}

Write-LogMessage "Script beendet" "INFO"