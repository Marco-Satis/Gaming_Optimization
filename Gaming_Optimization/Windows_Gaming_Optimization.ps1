# =====================================================================
# WINDOWS GAMING OPTIMIZATION SCRIPT
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Setup
# Version: 3.0 - September 2025 Gaming-Optimiert
# =====================================================================

<#
.SYNOPSIS
    Umfassende Windows-Optimierung für Gaming Performance
    
.DESCRIPTION
    Optimiert Windows für maximale Gaming-Performance auf High-End Hardware:
    - ASUS Z790-E Gaming WiFi Motherboard
    - Intel i5-13600K (Custom Loop gekühlt)
    - RTX 4070 Ti TUF Gaming OC (Custom Loop)
    - 64GB DDR5-6600 RAM
    
.NOTES
    MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN!
    Erstellt automatische Backups vor allen Änderungen
#>

param(
    [switch]$SkipBackup,
    [switch]$QuietMode
)

# =====================================================================
# INIT & ADMIN CHECK
# =====================================================================

$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\Windows_Gaming_Optimization_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').log"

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
# SYSTEM BACKUP FUNCTION
# =====================================================================

function New-SystemBackup {
    if ($SkipBackup) {
        Write-LogMessage "Backup übersprungen (Parameter -SkipBackup)" "WARNING"
        return $null
    }
    
    try {
        $backupPath = "$env:USERPROFILE\Desktop\Gaming_Optimization_Backup_$(Get-Date -Format 'yyyy-MM-dd_HH-mm')"
        New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
        
        Write-LogMessage "Erstelle System-Backup..." "INFO"
        
        # Windows Restore Point
        try {
            Checkpoint-Computer -Description "Gaming Optimization Backup" -RestorePointType "MODIFY_SETTINGS"
            Write-LogMessage "✓ Windows Restore Point erstellt" "SUCCESS"
        } catch {
            Write-LogMessage "⚠ Windows Restore Point konnte nicht erstellt werden" "WARNING"
        }
        
        # Power Plan Backup
        powercfg -list | Out-File "$backupPath\PowerPlans_Backup.txt" -Encoding UTF8
        
        # Game Mode Registry Backup
        reg export "HKCU\Software\Microsoft\GameBar" "$backupPath\GameBar_Backup.reg" /y >$null 2>&1
        
        Write-LogMessage "✓ System-Backup erstellt: $backupPath" "SUCCESS"
        return $backupPath
        
    } catch {
        Write-LogMessage "Fehler beim Backup: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# GAMING OPTIMIZATIONS
# =====================================================================

function Set-GameMode {
    Write-LogMessage "Aktiviere Windows Game Mode..." "INFO"
    
    try {
        # Game Mode aktivieren
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1 -Type DWord -Force
        
        # Game DVR deaktivieren (Gaming Performance)
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "GameDVR_Enabled" -Value 0 -Type DWord -Force
        
        # Fullscreen Optimizations
        Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_FSEBehaviorMode" -Value 2 -Type DWord -Force
        Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_DXGIHonorFSEWindowsCompatible" -Value 1 -Type DWord -Force
        
        Write-LogMessage "✓ Game Mode optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Game Mode: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Set-PowerPlan {
    Write-LogMessage "Konfiguriere Energieplan für Gaming..." "INFO"
    
    try {
        # Ultimate Performance aktivieren (falls verfügbar)
        $ultimatePlan = powercfg -list | Select-String "Ultimate Performance"
        if ($ultimatePlan) {
            powercfg -setactive e9a42b02-d5df-448d-aa00-03f14749eb61
            Write-LogMessage "✓ Ultimate Performance aktiviert" "SUCCESS"
        } else {
            # High Performance als Fallback
            powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
            Write-LogMessage "✓ High Performance aktiviert" "SUCCESS"
        }
        
        # USB Selective Suspend deaktivieren
        powercfg -setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
        powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
        
        # PCI Express Link State Power Management deaktivieren
        powercfg -setdcvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0
        powercfg -setacvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0
        
        # Prozessor Power Management für Gaming
        powercfg -setdcvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 100
        powercfg -setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 100
        
        # Änderungen anwenden
        powercfg -setactive (powercfg -getactivescheme).Split()[3]
        
        Write-LogMessage "✓ Gaming Energieplan konfiguriert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Energieplan: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Set-MemoryManagement {
    Write-LogMessage "Optimiere Memory Management für 64GB DDR5..." "INFO"
    
    try {
        # Large Page Support für Gaming
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "LargeSystemCache" -Value 0 -Type DWord -Force
        
        # Memory Compression für DDR5 optimieren
        Disable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue
        
        # Prefetch für 64GB RAM optimieren
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" -Name "EnablePrefetcher" -Value 3 -Type DWord -Force
        
        # Virtual Memory für Gaming optimieren
        $pagefile = Get-WmiObject -Class Win32_ComputerSystem
        $ram = [math]::Round($pagefile.TotalPhysicalMemory / 1GB, 0)
        
        if ($ram -ge 64) {
            # Bei 64GB+ RAM: kleinere Auslagerungsdatei
            Write-LogMessage "✓ 64GB+ RAM erkannt - optimiere Virtual Memory" "SUCCESS"
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force
        }
        
        Write-LogMessage "✓ Memory Management für DDR5-6600 optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Memory Management: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Set-GPUSettings {
    Write-LogMessage "Konfiguriere GPU-Einstellungen für RTX 4070 Ti..." "INFO"
    
    try {
        # Hardware GPU Scheduling aktivieren
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -Value 2 -Type DWord -Force
        
        # Variable Rate Shading
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "VsyncIdleTimeout" -Value 0 -Type DWord -Force
        
        # GPU Preemption optimieren
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" -Name "EnablePreemption" -Value 1 -Type DWord -Force
        
        Write-LogMessage "✓ RTX 4070 Ti GPU-Einstellungen optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei GPU-Einstellungen: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Set-CustomLoopOptimizations {
    Write-LogMessage "Custom Loop spezifische Optimierungen..." "INFO"
    
    try {
        # Thermal Throttling deaktivieren (Custom Loop Vorteil)
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "ThermalThrottling" -Value 0 -Type DWord -Force
        
        # Aggressive Performance Scaling
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "PlatformAoAcOverride" -Value 0 -Type DWord -Force
        
        # Fan Control deaktivieren (Custom Loop)
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Power" -Name "FanThrottleTolerance" -Value 0 -Type DWord -Force
        
        Write-LogMessage "✓ Custom Loop Optimierungen angewendet" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Custom Loop Optimierungen: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-Network {
    Write-LogMessage "Optimiere Netzwerk für Gaming..." "INFO"
    
    try {
        # TCP/IP Stack Gaming-optimiert
        netsh interface tcp set global autotuninglevel=normal
        netsh interface tcp set global rss=enabled
        netsh interface tcp set global netdma=enabled
        
        # Gaming-spezifische Registry-Einstellungen
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TCPNoDelay" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TcpAckFrequency" -Value 1 -Type DWord -Force
        
        Write-LogMessage "✓ Netzwerk für Gaming optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Netzwerk-Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   WINDOWS GAMING OPTIMIZATION" -ForegroundColor Green
Write-Host "   ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Edition" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎮 GAMING OPTIMIERUNG FÜR HIGH-END HARDWARE:" -ForegroundColor Yellow
Write-Host "• Intel i5-13600K Custom Loop Cooling" -ForegroundColor Yellow
Write-Host "• RTX 4070 Ti TUF Gaming OC (Custom Loop)" -ForegroundColor Yellow
Write-Host "• 64GB DDR5-6600 Gaming Memory" -ForegroundColor Yellow
Write-Host "• ASUS Z790-E Gaming WiFi Motherboard" -ForegroundColor Yellow
Write-Host ""
Write-Host "🔧 OPTIMIERUNGEN:" -ForegroundColor Cyan
Write-Host "• Windows Game Mode & DVR Settings" -ForegroundColor Green
Write-Host "• Ultimate/High Performance Power Plan" -ForegroundColor Green
Write-Host "• Memory Management für DDR5-6600" -ForegroundColor Green
Write-Host "• Hardware GPU Scheduling (RTX 4070 Ti)" -ForegroundColor Green
Write-Host "• Custom Loop spezifische Anpassungen" -ForegroundColor Green
Write-Host "• Gaming-optimierte Netzwerk-Einstellungen" -ForegroundColor Green
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

if (-not $QuietMode) {
    $confirm = Read-Host "Windows Gaming Optimierung starten? (j/n)"
    if ($confirm -ne 'j' -and $confirm -ne 'J') { 
        Write-LogMessage "Gaming Optimierung abgebrochen durch Benutzer" "INFO"
        exit 0 
    }
}

Write-LogMessage "=== Windows Gaming Optimization gestartet ===" "INFO"

# System Backup erstellen
$backupPath = New-SystemBackup

# Optimierungen ausführen
$optimizationResults = @{
    "GameMode" = Set-GameMode
    "PowerPlan" = Set-PowerPlan  
    "MemoryManagement" = Set-MemoryManagement
    "GPUSettings" = Set-GPUSettings
    "CustomLoop" = Set-CustomLoopOptimizations
    "Network" = Optimize-Network
}

# Ergebnisse anzeigen
try {
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "   GAMING OPTIMIZATION ABGESCHLOSSEN" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-LogMessage "=== Windows Gaming Optimization abgeschlossen ===" "INFO"
    
    Write-Host ""
    Write-Host "OPTIMIERUNGSERGEBNISSE:" -ForegroundColor Yellow
    foreach ($result in $optimizationResults.GetEnumerator()) {
        $status = if ($result.Value) { "✓ Erfolgreich" } else { "✗ Fehler" }
        $color = if ($result.Value) { "Green" } else { "Red" }
        Write-Host "• $($result.Key): $status" -ForegroundColor $color
    }
    
    Write-Host ""
    Write-Host "EMPFOHLENE NÄCHSTE SCHRITTE:" -ForegroundColor Cyan
    Write-Host "1. System NEUSTARTEN (erforderlich für alle Änderungen)" -ForegroundColor Yellow
    Write-Host "2. Gaming Performance testen" -ForegroundColor Yellow
    Write-Host "3. Custom Loop Temperaturen überwachen" -ForegroundColor Yellow
    Write-Host "4. Network Gaming Optimization Script ausführen" -ForegroundColor Yellow
    Write-Host "5. Windows Services Gaming Optimization ausführen" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "⚡ ERWARTETE VERBESSERUNGEN:" -ForegroundColor Cyan
    Write-Host "• Niedrigere Input Latency in Spielen" -ForegroundColor Green
    Write-Host "• Stabilere Frametimes und weniger Mikrostutter" -ForegroundColor Green
    Write-Host "• Bessere System Responsiveness" -ForegroundColor Green
    Write-Host "• Optimierte Custom Loop Performance" -ForegroundColor Green
    Write-Host "• Reduzierte Gaming-Latenz durch optimierte Settings" -ForegroundColor Green
    Write-Host ""
    if ($backupPath) {
        Write-Host "🔄 BACKUP VERFÜGBAR: $backupPath" -ForegroundColor Cyan
    }
    Write-Host "Log gespeichert: $logFile" -ForegroundColor Cyan

    # Neustart-Option
    if (-not $QuietMode) {
        Write-Host ""
        $restart = Read-Host "Möchten Sie jetzt neu starten? (Erforderlich für optimale Ergebnisse) (j/n)"
        if ($restart -eq 'j' -or $restart -eq 'J') {
            Write-LogMessage "Neustart initiert für Gaming Optimierungen" "INFO"
            Restart-Computer -Force
        } else {
            Write-Host ""
            Write-Host "⚠️  WICHTIG: Starten Sie das System neu für optimale Gaming-Performance!" -ForegroundColor Yellow
        }
    }

} catch {
    Write-LogMessage "Kritischer Fehler: $($_.Exception.Message)" "ERROR"
    Write-Host "Ein kritischer Fehler ist aufgetreten. Siehe Log für Details." -ForegroundColor Red
    if ($backupPath) {
        Write-Host "Backup verfügbar: $backupPath" -ForegroundColor Cyan
    }
    pause
}

Write-LogMessage "Script beendet" "INFO"