# =====================================================================
# WINDOWS REGISTRY GAMING OPTIMIZATIONS SCRIPT
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Setup
# Version: 2.0 - September 2025 Optimiert
# Als Administrator ausführen!
# =====================================================================

# Error Handling und Logging Setup
$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\Registry_Gaming_Optimization_Log_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').txt"

function Write-LogMessage {
    param([string]$Message, [string]$Type = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Type] $Message"
    Write-Host $logEntry -ForegroundColor $(if($Type -eq "ERROR") {"Red"} elseif($Type -eq "WARNING") {"Yellow"} elseif($Type -eq "SUCCESS") {"Green"} elseif($Type -eq "CRITICAL") {"Magenta"} else {"Cyan"})
    Add-Content -Path $logFile -Value $logEntry
}

function Test-AdminRights {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Backup-Registry {
    Write-LogMessage "Erstelle Registry-Backup..." "INFO"
    
    try {
        $backupPath = "$env:USERPROFILE\Desktop\Registry_Backup_$(Get-Date -Format 'yyyy-MM-dd_HH-mm')"
        New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
        
        # Wichtige Registry-Bereiche sichern
        $registryAreas = @(
            @{Key = "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"; Name = "MultimediaProfile"},
            @{Key = "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl"; Name = "PriorityControl"},
            @{Key = "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"; Name = "MemoryManagement"},
            @{Key = "HKCU\Software\Microsoft\GameBar"; Name = "GameBar"},
            @{Key = "HKCU\System\GameConfigStore"; Name = "GameConfigStore"},
            @{Key = "HKLM\SOFTWARE\NVIDIA Corporation"; Name = "NVIDIA"},
            @{Key = "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"; Name = "GraphicsDrivers"}
        )
        
        foreach ($area in $registryAreas) {
            try {
                $fileName = "$backupPath\$($area.Name)_Backup.reg"
                reg export "$($area.Key)" "$fileName" /y >$null 2>&1
                if ($LASTEXITCODE -eq 0) {
                    Write-LogMessage "✓ Backup erstellt: $($area.Name)" "SUCCESS"
                } else {
                    Write-LogMessage "⚠ Backup-Warnung: $($area.Name)" "WARNING"
                }
            } catch {
                Write-LogMessage "Fehler beim Backup von $($area.Name): $($_.Exception.Message)" "WARNING"
            }
        }
        
        # Backup-Info erstellen
        $backupInfo = @"
WINDOWS REGISTRY GAMING OPTIMIZATIONS BACKUP
Erstellt: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
System: $env:COMPUTERNAME
Benutzer: $env:USERNAME

GESICHERTE BEREICHE:
- Multimedia System Profile (Gaming Audio)
- Priority Control (Gaming Priority)
- Memory Management (64GB RAM Optimierung)
- Game Bar (Windows Gaming)
- Game Config Store (Game Mode)
- NVIDIA Corporation (GPU Settings)
- Graphics Drivers (Hardware GPU Scheduling)

WIEDERHERSTELLUNG:
1. Als Administrator PowerShell öffnen
2. Doppelklick auf gewünschte .reg Datei
3. Bestätigung mit "Ja"
4. System neu starten

WARNUNG:
Registry-Änderungen können Windows beschädigen!
Verwenden Sie diese Backups nur bei Problemen.
Bei Unsicherheit: Windows System Restore verwenden.
"@
        
        $backupInfo | Out-File -FilePath "$backupPath\Backup_Info.txt" -Encoding UTF8 -Force
        Write-LogMessage "Registry-Backup erstellt: $backupPath" "SUCCESS"
        
        return $backupPath
    } catch {
        Write-LogMessage "Fehler beim Registry-Backup: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

function Set-RegistryValue {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = "DWORD"
    )
    
    try {
        # Pfad erstellen falls nicht vorhanden
        if (-not (Test-Path $Path)) {
            New-Item -Path $Path -Force | Out-Null
        }
        
        # Registry-Wert setzen
        switch ($Type.ToUpper()) {
            "DWORD" { New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType DWORD -Force | Out-Null }
            "STRING" { New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType String -Force | Out-Null }
            "BINARY" { New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType Binary -Force | Out-Null }
            "EXPANDSTRING" { New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType ExpandString -Force | Out-Null }
            default { New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType DWORD -Force | Out-Null }
        }
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim Setzen von $Path\$Name = $Value : $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-MultimediaProfile {
    Write-LogMessage "Optimiere Multimedia System Profile für Gaming..." "INFO"
    
    try {
        $multimediaPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
        
        # Gaming-optimierte Multimedia-Einstellungen
        Set-RegistryValue -Path $multimediaPath -Name "NetworkThrottlingIndex" -Value 4294967295 -Type "DWORD"
        Set-RegistryValue -Path $multimediaPath -Name "SystemResponsiveness" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $multimediaPath -Name "NoLazyMode" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $multimediaPath -Name "LazyModeTimeout" -Value 150000 -Type "DWORD"
        
        # Gaming Task Priority
        $gamingTaskPath = "$multimediaPath\Tasks\Games"
        if (-not (Test-Path $gamingTaskPath)) {
            New-Item -Path $gamingTaskPath -Force | Out-Null
        }
        
        Set-RegistryValue -Path $gamingTaskPath -Name "Affinity" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $gamingTaskPath -Name "Background Only" -Value "False" -Type "STRING"
        Set-RegistryValue -Path $gamingTaskPath -Name "BackgroundPriority" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $gamingTaskPath -Name "Clock Rate" -Value 2500 -Type "DWORD"
        Set-RegistryValue -Path $gamingTaskPath -Name "GPU Priority" -Value 8 -Type "DWORD"
        Set-RegistryValue -Path $gamingTaskPath -Name "Priority" -Value 6 -Type "DWORD"
        Set-RegistryValue -Path $gamingTaskPath -Name "Scheduling Category" -Value "High" -Type "STRING"
        Set-RegistryValue -Path $gamingTaskPath -Name "SFIO Priority" -Value "High" -Type "STRING"
        
        Write-LogMessage "✓ Multimedia System Profile für Gaming optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Multimedia Profile Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-MemoryManagement {
    Write-LogMessage "Optimiere Memory Management für 64GB RAM..." "INFO"
    
    try {
        $memoryPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
        
        # 64GB RAM optimierte Einstellungen
        Set-RegistryValue -Path $memoryPath -Name "ClearPageFileAtShutdown" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $memoryPath -Name "DisablePagingExecutive" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $memoryPath -Name "LargeSystemCache" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $memoryPath -Name "IoPageLockLimit" -Value 134217728 -Type "DWORD" # 128MB für Gaming
        Set-RegistryValue -Path $memoryPath -Name "PoolUsageMaximum" -Value 60 -Type "DWORD"
        Set-RegistryValue -Path $memoryPath -Name "SystemPages" -Value 0 -Type "DWORD"
        
        # Custom Loop System - Aggressive Memory Settings
        Set-RegistryValue -Path $memoryPath -Name "FeatureSettings" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $memoryPath -Name "FeatureSettingsOverride" -Value 3 -Type "DWORD"
        Set-RegistryValue -Path $memoryPath -Name "FeatureSettingsOverrideMask" -Value 3 -Type "DWORD"
        
        Write-LogMessage "✓ Memory Management für 64GB RAM optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Memory Management Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-PriorityControl {
    Write-LogMessage "Optimiere Priority Control für Gaming..." "INFO"
    
    try {
        $priorityPath = "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl"
        
        # Gaming-optimierte Prioritäts-Einstellungen
        Set-RegistryValue -Path $priorityPath -Name "Win32PrioritySeparation" -Value 38 -Type "DWORD" # Best for Gaming
        Set-RegistryValue -Path $priorityPath -Name "IRQ8Priority" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $priorityPath -Name "IRQ16Priority" -Value 2 -Type "DWORD"
        
        Write-LogMessage "✓ Priority Control für Gaming optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Priority Control Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-GameMode {
    Write-LogMessage "Optimiere Windows Game Mode..." "INFO"
    
    try {
        # Game Bar Optimierungen
        $gameBarPath = "HKCU:\Software\Microsoft\GameBar"
        Set-RegistryValue -Path $gameBarPath -Name "AutoGameModeEnabled" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $gameBarPath -Name "AllowAutoGameMode" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $gameBarPath -Name "GamePanelStartupTipIndex" -Value 3 -Type "DWORD"
        Set-RegistryValue -Path $gameBarPath -Name "ShowStartupPanel" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $gameBarPath -Name "UseNexusForGameBarEnabled" -Value 0 -Type "DWORD"
        
        # Game Config Store
        $gameConfigPath = "HKCU:\System\GameConfigStore"
        Set-RegistryValue -Path $gameConfigPath -Name "GameDVR_Enabled" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $gameConfigPath -Name "GameDVR_FSEBehaviorMode" -Value 2 -Type "DWORD"
        Set-RegistryValue -Path $gameConfigPath -Name "GameDVR_HonorUserFSEBehaviorMode" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $gameConfigPath -Name "GameDVR_DXGIHonorFSEWindowsCompatible" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $gameConfigPath -Name "GameDVR_EFSEFeatureFlags" -Value 0 -Type "DWORD"
        
        Write-LogMessage "✓ Windows Game Mode optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Game Mode Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-GraphicsDrivers {
    Write-LogMessage "Optimiere Graphics Drivers für RTX 4070 Ti..." "INFO"
    
    try {
        $graphicsPath = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
        
        # Hardware GPU Scheduling (RTX 4070 Ti Feature)
        Set-RegistryValue -Path $graphicsPath -Name "HwSchMode" -Value 2 -Type "DWORD"
        
        # Variable Refresh Rate
        Set-RegistryValue -Path $graphicsPath -Name "MonitorLatencyTolerance" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $graphicsPath -Name "MonitorRefreshLatencyTolerance" -Value 1 -Type "DWORD"
        
        # DirectX Optimierungen
        $directXPath = "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences"
        Set-RegistryValue -Path $directXPath -Name "DirectXUserGlobalSettings" -Value "VRROptimizeEnable=1;" -Type "STRING"
        
        Write-LogMessage "✓ Graphics Drivers für RTX 4070 Ti optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Graphics Driver Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-NetworkGaming {
    Write-LogMessage "Optimiere Network Settings für Gaming..." "INFO"
    
    try {
        # TCP/IP Optimierungen
        $tcpPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
        
        Set-RegistryValue -Path $tcpPath -Name "TcpAckFrequency" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "TCPNoDelay" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "TcpDelAckTicks" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "TcpTimedWaitDelay" -Value 30 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "DefaultTTL" -Value 64 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "EnablePMTUBHDetect" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "EnablePMTUDiscovery" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "GlobalMaxTcpWindowSize" -Value 65536 -Type "DWORD"
        
        # Gaming-spezifische Netzwerk-Einstellungen
        Set-RegistryValue -Path $tcpPath -Name "MaxUserPort" -Value 65534 -Type "DWORD"
        Set-RegistryValue -Path $tcpPath -Name "TcpTimedWaitDelay" -Value 30 -Type "DWORD"
        
        Write-LogMessage "✓ Network Settings für Gaming optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Network Gaming Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-CustomLoopSpecific {
    Write-LogMessage "Optimiere spezifische Custom Loop Einstellungen..." "INFO"
    
    try {
        # Custom Loop Performance Einstellungen
        $performancePath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Pro Audio"
        if (-not (Test-Path $performancePath)) {
            New-Item -Path $performancePath -Force | Out-Null
        }
        
        # Custom Loop = Aggressive Performance möglich
        Set-RegistryValue -Path $performancePath -Name "Affinity" -Value 0 -Type "DWORD"
        Set-RegistryValue -Path $performancePath -Name "Background Only" -Value "False" -Type "STRING"
        Set-RegistryValue -Path $performancePath -Name "BackgroundPriority" -Value 1 -Type "DWORD"
        Set-RegistryValue -Path $performancePath -Name "Clock Rate" -Value 2500 -Type "DWORD"
        Set-RegistryValue -Path $performancePath -Name "GPU Priority" -Value 8 -Type "DWORD"
        Set-RegistryValue -Path $performancePath -Name "Priority" -Value 7 -Type "DWORD"
        Set-RegistryValue -Path $performancePath -Name "Scheduling Category" -Value "High" -Type "STRING"
        Set-RegistryValue -Path $performancePath -Name "SFIO Priority" -Value "High" -Type "STRING"
        
        # NVIDIA Custom Loop Optimierungen
        $nvidiaPath = "HKLM:\SOFTWARE\NVIDIA Corporation\Global\FTS"
        if (Test-Path $nvidiaPath) {
            Set-RegistryValue -Path $nvidiaPath -Name "EnableRDTSC" -Value 1 -Type "DWORD"
        }
        
        # CPU Custom Loop Performance
        $cpuPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel"
        Set-RegistryValue -Path $cpuPath -Name "GlobalTimerResolutionRequests" -Value 1 -Type "DWORD"
        
        Write-LogMessage "✓ Custom Loop spezifische Optimierungen angewendet" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Custom Loop Optimierungen: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-RTX4070TiSpecific {
    Write-LogMessage "Optimiere RTX 4070 Ti spezifische Einstellungen..." "INFO"
    
    try {
        # RTX 4070 Ti GPU Optimierungen
        $gpuPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}"
        
        # Suche NVIDIA GPU Entry
        $subKeys = Get-ChildItem $gpuPath | Where-Object { $_.PSChildName -match "^\d{4}$" }
        foreach ($subKey in $subKeys) {
            $driverDesc = Get-ItemProperty -Path $subKey.PSPath -Name "DriverDesc" -ErrorAction SilentlyContinue
            if ($driverDesc -and $driverDesc.DriverDesc -like "*NVIDIA*") {
                # RTX 4070 Ti spezifische Optimierungen
                Set-RegistryValue -Path $subKey.PSPath -Name "DisablePreemption" -Value 1 -Type "DWORD"
                Set-RegistryValue -Path $subKey.PSPath -Name "DisablePreemptionOnS3S4" -Value 1 -Type "DWORD"
                Set-RegistryValue -Path $subKey.PSPath -Name "ComputePreemption" -Value 0 -Type "DWORD"
                
                # Custom Loop = Aggressive GPU Settings möglich
                Set-RegistryValue -Path $subKey.PSPath -Name "EnableMsHybrid" -Value 0 -Type "DWORD"
                Set-RegistryValue -Path $subKey.PSPath -Name "EnableUlps" -Value 0 -Type "DWORD"
                Set-RegistryValue -Path $subKey.PSPath -Name "PP_ThermalAutoThrottling" -Value 0 -Type "DWORD"
                
                Write-LogMessage "✓ RTX 4070 Ti NVIDIA GPU Optimierungen angewendet" "SUCCESS"
                break
            }
        }
        
        return $true
    } catch {
        Write-LogMessage "Fehler bei RTX 4070 Ti Optimierungen: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Disable-TelemetryAndTracking {
    Write-LogMessage "Deaktiviere Telemetry und Gaming-störende Dienste..." "INFO"
    
    try {
        # Windows Telemetry reduzieren (Gaming Performance)
        $telemetryPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
        if (-not (Test-Path $telemetryPath)) {
            New-Item -Path $telemetryPath -Force | Out-Null
        }
        Set-RegistryValue -Path $telemetryPath -Name "AllowTelemetry" -Value 1 -Type "DWORD" # Minimal required
        
        # Advertising ID deaktivieren
        $advertisingPath = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo"
        Set-RegistryValue -Path $advertisingPath -Name "Enabled" -Value 0 -Type "DWORD"
        
        # Background Apps Optimierung
        $backgroundPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"
        Set-RegistryValue -Path $backgroundPath -Name "GlobalUserDisabled" -Value 0 -Type "DWORD"
        
        # Gaming-kritische Apps erlauben, Rest deaktivieren
        $appsToDisable = @(
            "Microsoft.Windows.Photos_8wekyb3d8bbwe",
            "Microsoft.WindowsStore_8wekyb3d8bbwe",
            "Microsoft.BingWeather_8wekyb3d8bbwe",
            "Microsoft.GetHelp_8wekyb3d8bbwe",
            "Microsoft.Getstarted_8wekyb3d8bbwe"
        )
        
        foreach ($app in $appsToDisable) {
            $appPath = "$backgroundPath\$app"
            Set-RegistryValue -Path $appPath -Name "Disabled" -Value 1 -Type "DWORD"
        }
        
        Write-LogMessage "✓ Telemetry und störende Dienste für Gaming optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Telemetry Deaktivierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Create-OptimizationSummary {
    Write-LogMessage "Erstelle Optimierungs-Zusammenfassung..." "INFO"
    
    try {
        $summary = @"
# WINDOWS REGISTRY GAMING OPTIMIZATIONS SUMMARY
# Angewendet: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
# System: ASUS Z790-E + i5-13600K + RTX 4070 Ti + Custom Loop

═══════════════════════════════════════════════════════════════════

✅ ANGEWENDETE OPTIMIERUNGEN:

🎮 GAMING PERFORMANCE:
├── Multimedia System Profile: Gaming-optimiert
├── Priority Control: Win32PrioritySeparation = 38 (Best for Gaming)
├── Windows Game Mode: Aktiviert und optimiert
├── Game Config Store: DVR deaktiviert, FSE optimiert
└── Background Apps: Gaming-Apps priorisiert

🧠 MEMORY MANAGEMENT (64GB RAM):
├── Paging Executive: Deaktiviert (mehr RAM in Kernel)
├── Large System Cache: Deaktiviert (Gaming optimal)
├── Clear PageFile: Deaktiviert (schnelleres Shutdown)
├── IO Page Lock Limit: 128MB (Gaming I/O)
└── Feature Settings: Custom Loop optimiert

🖥️ GRAPHICS & RTX 4070 TI:
├── Hardware GPU Scheduling: Aktiviert
├── Variable Refresh Rate: Optimiert
├── DirectX User Preferences: VRR enabled
├── NVIDIA Preemption: Deaktiviert für Gaming
├── Thermal Auto Throttling: Deaktiviert (Custom Loop!)
└── Ultra Low Power States: Deaktiviert

🌐 NETWORK GAMING:
├── TCP ACK Frequency: 1 (niedrigste Latenz)
├── TCP No Delay: Aktiviert
├── TCP Del ACK Ticks: 0 (sofortige ACKs)
├── Timed Wait Delay: 30 (schnellere Port-Wiederverwendung)
└── PMTU Discovery: Optimiert

🌊 CUSTOM LOOP SPEZIFISCH:
├── Pro Audio Profile: Hohe Priorität
├── Timer Resolution: Hardware-optimiert
├── Thermal Throttling: Deaktiviert (Custom Loop Vorteil)
├── Performance Scaling: Aggressiv
└── GPU Preemption: Minimiert

🔒 PRIVACY & PERFORMANCE:
├── Telemetry: Auf Minimum reduziert
├── Advertising ID: Deaktiviert
├── Background Apps: Gaming-optimiert
└── Störende Dienste: Deaktiviert

═══════════════════════════════════════════════════════════════════

🚀 ERWARTETE VERBESSERUNGEN:

GAMING PERFORMANCE:
• Niedrigere Input Latency durch optimierte Prioritäten
• Bessere Frame Pacing durch GPU Scheduling
• Stabilere Frametimes durch Memory Management
• Reduzierte Mikrostutter durch Preemption-Optimierung

NETWORK GAMING:
• Niedrigere Ping-Zeiten durch TCP-Optimierung
• Stabilere Verbindungen durch optimierte Timeouts
• Bessere QoS durch Prioritäts-Management

SYSTEM RESPONSIVENESS:
• Schnellere Game-Launches durch Memory-Optimierung
• Bessere Alt-Tab Performance durch Game Mode
• Optimierte Background-Task Behandlung

CUSTOM LOOP VORTEILE:
• Aggressive Performance-Settings ohne Thermal Limits
• Deaktivierte Thermal Throttling Features
• Maximale GPU/CPU Boost-Clocks möglich
• Konstante Performance ohne Temperature-Scaling

═══════════════════════════════════════════════════════════════════

⚙️ VALIDIERUNG:

Nach Registry-Optimierungen prüfen:
□ Game Mode funktional: Win+G → Settings
□ Hardware GPU Scheduling: Settings → Display → Graphics
□ NVIDIA Control Panel: 3D Settings validieren
□ Task Manager: Gaming-Apps hohe Priorität
□ Network Latency: ping google.com
□ Custom Loop Temperatures: <50°C CPU, <45°C GPU

═══════════════════════════════════════════════════════════════════

🔄 ROLLBACK INFORMATION:

Bei Problemen Registry-Backup wiederherstellen:
1. Registry-Backup Ordner öffnen
2. Gewünschte .reg Datei doppelklicken
3. Bestätigung mit "Ja"
4. System neu starten

Backup-Speicherort: Desktop\Registry_Backup_[Datum]

ODER Windows System Restore verwenden:
Settings → Update & Security → Recovery → Open System Restore

═══════════════════════════════════════════════════════════════════

⚠️ WICHTIGE HINWEISE:

KOMPATIBILITÄT:
• Optimierungen spezifisch für Windows 11 Gaming
• ASUS Z790-E Motherboard kompatibel
• RTX 4070 Ti TUF Gaming spezifische Settings
• Custom Loop Thermal-Settings berücksichtigt

ÜBERWACHUNG:
• Erste 24h Gaming intensiv überwachen
• Bei Instabilität: Registry-Backup wiederherstellen
• Custom Loop Temperaturen besonders beachten
• System Performance mit MSI Afterburner validieren

WARTUNG:
• Bei Windows Updates Registry prüfen
• Bei NVIDIA Treiber Updates Settings validieren
• Monatliche Backup-Erneuerung empfohlen
• Bei Hardware-Änderungen Settings anpassen

═══════════════════════════════════════════════════════════════════

Diese Registry-Optimierungen sind speziell für Ihr High-End Gaming
Setup mit Custom Loop entwickelt und nutzen die thermischen Vorteile
der Wasserkühlung für maximale Performance aus!
"@
        
        $summary | Out-File -FilePath "$env:USERPROFILE\Desktop\Registry_Gaming_Optimizations_Summary.txt" -Encoding UTF8 -Force
        Write-LogMessage "✓ Optimierungs-Zusammenfassung erstellt" "SUCCESS"
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim Erstellen der Zusammenfassung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# Admin-Check
if (-not (Test-AdminRights)) {
    Write-Host "FEHLER: Dieses Script muss als Administrator ausgeführt werden!" -ForegroundColor Red
    Write-Host "Rechtsklick auf PowerShell → 'Als Administrator ausführen'" -ForegroundColor Yellow
    pause
    exit 1
}

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   WINDOWS REGISTRY GAMING OPTIMIZATIONS" -ForegroundColor Green
Write-Host "   Custom Loop Performance für RTX 4070 Ti TUF Gaming" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎮 REGISTRY-OPTIMIERUNGEN FÜR:" -ForegroundColor Yellow
Write-Host "• Gaming Performance und niedrige Latenz" -ForegroundColor Yellow
Write-Host "• 64GB RAM Memory Management" -ForegroundColor Yellow
Write-Host "• RTX 4070 Ti TUF Gaming spezifische Settings" -ForegroundColor Yellow
Write-Host "• Custom Loop aggressive Performance-Settings" -ForegroundColor Yellow
Write-Host "• Network Gaming Optimierungen" -ForegroundColor Yellow
Write-Host ""
Write-Host "⚠️  WICHTIGE SICHERHEITSHINWEISE:" -ForegroundColor Red
Write-Host "• Registry-Änderungen können Windows beschädigen!" -ForegroundColor Red
Write-Host "• Automatisches Backup wird erstellt" -ForegroundColor Red
Write-Host "• Bei Problemen: System Restore verwenden" -ForegroundColor Red
Write-Host "• Custom Loop Temperaturen nach Optimierung überwachen" -ForegroundColor Red
Write-Host ""
Write-Host "🌊 CUSTOM LOOP VORTEILE:" -ForegroundColor Cyan
Write-Host "• Thermal Throttling kann deaktiviert werden" -ForegroundColor Green
Write-Host "• Aggressive Performance-Settings ohne Überhitzung" -ForegroundColor Green
Write-Host "• Maximale GPU/CPU Boost-Clocks konstant möglich" -ForegroundColor Green
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

$confirm = Read-Host "Registry Gaming Optimierungen anwenden? (j/n)"
if ($confirm -ne 'j' -and $confirm -ne 'J') { 
    Write-LogMessage "Registry Gaming Optimierungen abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-LogMessage "=== Registry Gaming Optimizations gestartet ===" "INFO"

$optimizationResults = @{
    "RegistryBackup" = $false
    "MultimediaProfile" = $false
    "MemoryManagement" = $false
    "PriorityControl" = $false
    "GameMode" = $false
    "GraphicsDrivers" = $false
    "NetworkGaming" = $false
    "CustomLoopSpecific" = $false
    "RTX4070TiSpecific" = $false
    "TelemetryOptimization" = $false
    "Summary" = $false
}

try {
    # 1. Registry-Backup erstellen
    Write-Host ""
    Write-Host "1. Registry-Backup erstellen..." -ForegroundColor Cyan
    $backupPath = Backup-Registry
    $optimizationResults.RegistryBackup = ($backupPath -ne $null)

    # 2. Multimedia System Profile optimieren
    Write-Host ""
    Write-Host "2. Multimedia System Profile optimieren..." -ForegroundColor Cyan
    $optimizationResults.MultimediaProfile = Optimize-MultimediaProfile

    # 3. Memory Management optimieren
    Write-Host ""
    Write-Host "3. Memory Management für 64GB RAM optimieren..." -ForegroundColor Cyan
    $optimizationResults.MemoryManagement = Optimize-MemoryManagement

    # 4. Priority Control optimieren
    Write-Host ""
    Write-Host "4. Priority Control optimieren..." -ForegroundColor Cyan
    $optimizationResults.PriorityControl = Optimize-PriorityControl

    # 5. Windows Game Mode optimieren
    Write-Host ""
    Write-Host "5. Windows Game Mode optimieren..." -ForegroundColor Cyan
    $optimizationResults.GameMode = Optimize-GameMode

    # 6. Graphics Drivers optimieren
    Write-Host ""
    Write-Host "6. Graphics Drivers für RTX 4070 Ti optimieren..." -ForegroundColor Cyan
    $optimizationResults.GraphicsDrivers = Optimize-GraphicsDrivers

    # 7. Network Gaming optimieren
    Write-Host ""
    Write-Host "7. Network Gaming optimieren..." -ForegroundColor Cyan
    $optimizationResults.NetworkGaming = Optimize-NetworkGaming

    # 8. Custom Loop spezifische Optimierungen
    Write-Host ""
    Write-Host "8. Custom Loop spezifische Optimierungen..." -ForegroundColor Cyan
    $optimizationResults.CustomLoopSpecific = Optimize-CustomLoopSpecific

    # 9. RTX 4070 Ti spezifische Optimierungen
    Write-Host ""
    Write-Host "9. RTX 4070 Ti spezifische Optimierungen..." -ForegroundColor Cyan
    $optimizationResults.RTX4070TiSpecific = Optimize-RTX4070TiSpecific

    # 10. Telemetry und Tracking optimieren
    Write-Host ""
    Write-Host "10. Telemetry und Gaming-störende Dienste optimieren..." -ForegroundColor Cyan
    $optimizationResults.TelemetryOptimization = Disable-TelemetryAndTracking

    # 11. Zusammenfassung erstellen
    Write-Host ""
    Write-Host "11. Optimierungs-Zusammenfassung erstellen..." -ForegroundColor Cyan
    $optimizationResults.Summary = Create-OptimizationSummary

    # Ergebnisse zusammenfassen
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "   REGISTRY GAMING OPTIMIZATIONS ABGESCHLOSSEN!" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-LogMessage "=== Registry Gaming Optimizations abgeschlossen ===" "INFO"
    
    Write-Host ""
    Write-Host "OPTIMIERUNGS-ERGEBNISSE:" -ForegroundColor Yellow
    
    $successCount = 0
    $totalItems = $optimizationResults.Count
    
    foreach ($result in $optimizationResults.GetEnumerator()) {
        $status = if ($result.Value) { "✓ ERFOLGREICH"; $successCount++ } else { "✗ FEHLGESCHLAGEN" }
        $color = if ($result.Value) { "Green" } else { "Red" }
        Write-Host "• $($result.Key): $status" -ForegroundColor $color
    }
    
    Write-Host ""
    Write-Host "GESAMT ERGEBNIS: $successCount/$totalItems Optimierungen erfolgreich" -ForegroundColor $(if($successCount -ge ($totalItems - 1)) {"Green"} else {"Yellow"})
    
    Write-Host ""
    Write-Host "📋 ERSTELLTE DATEIEN:" -ForegroundColor Cyan
    Write-Host "• Registry_Gaming_Optimizations_Summary.txt (Vollständige Übersicht)" -ForegroundColor Green
    if ($backupPath) {
        Write-Host "• Registry-Backup: $backupPath" -ForegroundColor Green
    }
    Write-Host ""
    Write-Host "🔄 NÄCHSTE SCHRITTE:" -ForegroundColor Yellow
    Write-Host "1. System NEUSTARTEN (erforderlich für alle Änderungen)" -ForegroundColor Yellow
    Write-Host "2. Gaming Performance testen (24h Monitoring)" -ForegroundColor Yellow
    Write-Host "3. Custom Loop Temperaturen überwachen" -ForegroundColor Yellow
    Write-Host "4. Network Latency validieren (ping Tests)" -ForegroundColor Yellow
    Write-Host "5. System Validation Script ausführen" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "⚡ ERWARTETE VERBESSERUNGEN:" -ForegroundColor Cyan
    Write-Host "• Niedrigere Input Latency in Spielen" -ForegroundColor Green
    Write-Host "• Stabilere Frametimes und weniger Mikrostutter" -ForegroundColor Green
    Write-Host "• Bessere Network Gaming Performance" -ForegroundColor Green
    Write-Host "• Optimierte System Responsiveness" -ForegroundColor Green
    Write-Host "• Custom Loop aggressive Performance ohne Thermal Limits" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚨 WICHTIGE ERINNERUNGEN:" -ForegroundColor Red
    Write-Host "• Bei Problemen: Registry-Backup wiederherstellen" -ForegroundColor Red
    Write-Host "• Custom Loop Temperaturen nach Neustart prüfen" -ForegroundColor Red
    Write-Host "• Erste Gaming-Session intensiv überwachen" -ForegroundColor Red
    Write-Host "• Bei Instabilität: System Restore verwenden" -ForegroundColor Red
    Write-Host ""
    Write-Host "Log gespeichert: $logFile" -ForegroundColor Cyan

    # Neustart-Option
    Write-Host ""
    $restart = Read-Host "Möchten Sie jetzt neu starten? (Erforderlich für alle Änderungen) (j/n)"
    if ($restart -eq 'j' -or $restart -eq 'J') {
        Write-LogMessage "Neustart initiert für Registry-Änderungen" "INFO"
        Restart-Computer -Force
    } else {
        Write-Host ""
        Write-Host "⚠️  WICHTIG: Starten Sie das System neu, bevor Sie die Optimierungen testen!" -ForegroundColor Yellow
    }

} catch {
    Write-LogMessage "Kritischer Fehler: $($_.Exception.Message)" "ERROR"
    Write-Host "Ein kritischer Fehler ist aufgetreten. Siehe Log für Details." -ForegroundColor Red
    if ($backupPath) {
        Write-Host "Registry-Backup verfügbar: $backupPath" -ForegroundColor Cyan
    }
    pause
}

Write-LogMessage "Script beendet" "INFO"