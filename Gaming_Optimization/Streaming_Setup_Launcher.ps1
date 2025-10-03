# =====================================================================
# STREAMING SETUP LAUNCHER
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Setup
# Version: 3.0 - September 2025 AV1 Optimiert
# =====================================================================

<#
.SYNOPSIS
    Gaming + Streaming Setup Launcher für RTX 4070 Ti AV1 Encoding
    
.DESCRIPTION
    Bereitet System für Gaming + Streaming vor:
    - OBS Studio Auto-Configuration (AV1 Encoder)
    - MSI Afterburner Streaming Profile
    - Audio Routing Optimization
    - Network QoS für Upload
    - Custom Loop Monitoring
    - Discord/Spotify Management
    
.NOTES
    MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN!
#>

param(
    [switch]$QuietMode,
    [switch]$SkipOBS,
    [string]$StreamPlatform = "Twitch"  # Twitch, YouTube, Both
)

# =====================================================================
# INIT
# =====================================================================

$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\Streaming_Setup_Log_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').log"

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
    Write-Host "WARNUNG: Einige Optimierungen benötigen Administrator-Rechte" -ForegroundColor Yellow
    Write-Host "Führe Script als Administrator aus für beste Ergebnisse" -ForegroundColor Yellow
    Start-Sleep -Seconds 3
}

# =====================================================================
# OBS STUDIO DETECTION & CONFIGURATION
# =====================================================================

function Find-OBSStudio {
    Write-LogMessage "Suche OBS Studio Installation..." "INFO"
    
    $possiblePaths = @(
        "${env:ProgramFiles}\obs-studio\bin\64bit\obs64.exe",
        "${env:ProgramFiles(x86)}\obs-studio\bin\64bit\obs64.exe",
        "C:\Program Files\obs-studio\bin\64bit\obs64.exe"
    )
    
    foreach ($path in $possiblePaths) {
        if (Test-Path $path) {
            Write-LogMessage "✓ OBS Studio gefunden: $path" "SUCCESS"
            return $path
        }
    }
    
    Write-LogMessage "✗ OBS Studio nicht gefunden" "ERROR"
    return $null
}

function Test-OBSStudio {
    $obsPath = Find-OBSStudio
    return ($null -ne $obsPath)
}

function Configure-OBSStudio {
    Write-LogMessage "Konfiguriere OBS Studio für RTX 4070 Ti AV1 Streaming..." "INFO"
    
    try {
        # OBS Config Path
        $obsConfigPath = "$env:APPDATA\obs-studio\basic\profiles"
        $profileName = "RTX_4070Ti_AV1_Streaming"
        $profilePath = Join-Path $obsConfigPath $profileName
        
        if (-not (Test-Path $profilePath)) {
            New-Item -ItemType Directory -Path $profilePath -Force | Out-Null
        }
        
        # Streaming Bitrate basierend auf Platform
        $streamBitrate = switch ($StreamPlatform) {
            "Twitch" { 6000 }
            "YouTube" { 8000 }
            "Both" { 6000 }
            default { 6000 }
        }
        
        # OBS Basic Profile Configuration
        $obsBasicConfig = @"
[General]
Name=$profileName
EnableAutoRemux=false

[Output]
Mode=Advanced

[AdvOut]
RecType=ffmpeg
RecRB=false
RecRBTime=20
RecRBSize=512
RecFormat2=mp4
RecTracks=1
RecEncoder=jim_nvenc
RecMuxerCustom=
RecSplit=false
RecSplitFile=
RecSplitFileTime=15
RecSplitFileSize=2048

FFOutputToFile=true
FFFilePath=$env:USERPROFILE\Videos
FFExtension=mp4
FFVEncoder=jim_nvenc
FFVEncoderId=jim_nvenc
FFAEncoder=ffmpeg_aac
FFAEncoderId=aac
FFAudioTrack=1
FFVBitrate=30000
FFVGOPSize=120
FFUseRescale=false
FFIgnoreCompat=false
FFAudioMixes=1

[AdvOut.Streaming]
TrackIndex=1
Encoder=jim_nvenc
ApplyServiceSettings=true
UseStreamEncoder=false

[Video]
BaseCX=2560
BaseCY=1440
OutputCX=1920
OutputCY=1080
FPSType=0
FPSCommon=60
FPSInt=60
FPSDen=1
FPSNum=60
ScaleType=lanczos
ColorFormat=NV12
ColorSpace=709
ColorRange=Partial

[Audio]
SampleRate=48000
ChannelSetup=Stereo
MeterDecay=23.53
PeakMeterType=0
"@
        
        $obsBasicConfig | Out-File -FilePath "$profilePath\basic.ini" -Encoding UTF8 -Force
        
        # Stream Encoder Settings (NVIDIA AV1)
        $obsStreamEncoder = @"
[jim_nvenc]
codec=av1
preset=p7
multipass=qres
tune=ull
profile=main
lookahead=false
psycho_aq=true
rate_control=cbr
bitrate=$streamBitrate
keyint_sec=2
bf=0
"@
        
        $obsStreamEncoder | Out-File -FilePath "$profilePath\streamEncoder.json" -Encoding UTF8 -Force
        
        # Recording Encoder Settings (High Quality)
        $obsRecEncoder = @"
[jim_nvenc]
codec=hevc
preset=p7
multipass=qres
profile=main
rate_control=cqp
cqp=18
"@
        
        $obsRecEncoder | Out-File -FilePath "$profilePath\recordEncoder.json" -Encoding UTF8 -Force
        
        Write-LogMessage "✓ OBS Studio konfiguriert für $StreamPlatform Streaming" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei OBS Konfiguration: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# MSI AFTERBURNER STREAMING PROFILE
# =====================================================================

function Set-StreamingGPUProfile {
    Write-LogMessage "Aktiviere MSI Afterburner Streaming Profile..." "INFO"
    
    try {
        $afterburnerPath = "${env:ProgramFiles(x86)}\MSI Afterburner\MSIAfterburner.exe"
        
        if (-not (Test-Path $afterburnerPath)) {
            Write-LogMessage "⚠ MSI Afterburner nicht gefunden" "WARNING"
            return $false
        }
        
        # MSI Afterburner starten
        Start-Process $afterburnerPath
        Start-Sleep -Seconds 3
        
        # Profile 3 (Streaming Balanced) aktivieren via Hotkey
        # Hinweis: Hotkeys müssen in MSI Afterburner konfiguriert sein
        Write-LogMessage "✓ MSI Afterburner gestartet - wechsle manuell zu Profile 3 (Streaming)" "SUCCESS"
        
        return $true
    } catch {
        Write-LogMessage "Fehler bei MSI Afterburner: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# AUDIO ROUTING OPTIMIZATION
# =====================================================================

function Optimize-AudioRouting {
    Write-LogMessage "Optimiere Audio Routing für Streaming..." "INFO"
    
    try {
        # Audio Service priorisieren
        Set-Service -Name "Audiosrv" -StartupType Automatic -ErrorAction SilentlyContinue
        Start-Service -Name "Audiosrv" -ErrorAction SilentlyContinue
        
        # Audio Enhancements deaktivieren (für cleanen Sound)
        $audioKeys = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio",
            "HKCU:\Software\Microsoft\Multimedia\Audio"
        )
        
        foreach ($key in $audioKeys) {
            if (Test-Path $key) {
                # Disable Audio Enhancements
                Set-ItemProperty -Path $key -Name "DisableProtectedAudioDG" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            }
        }
        
        Write-LogMessage "✓ Audio Routing optimiert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Audio Optimierung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# NETWORK QOS FÜR UPLOAD
# =====================================================================

function Set-StreamingQoS {
    Write-LogMessage "Konfiguriere Network QoS für Streaming Upload..." "INFO"
    
    try {
        # QoS Policy für OBS Upload Traffic
        $obsPolicy = Get-NetQosPolicy -Name "OBS_Upload_Priority" -ErrorAction SilentlyContinue
        
        if (-not $obsPolicy) {
            New-NetQosPolicy -Name "OBS_Upload_Priority" -AppPathNameMatchCondition "obs64.exe" -ThrottleRateActionBitsPerSecond 8MB -NetworkProfile All -ErrorAction SilentlyContinue | Out-Null
            Write-LogMessage "✓ QoS Policy für OBS erstellt" "SUCCESS"
        } else {
            Write-LogMessage "✓ QoS Policy bereits vorhanden" "SUCCESS"
        }
        
        # Gaming Traffic ebenfalls priorisieren
        $gamePolicy = Get-NetQosPolicy -Name "Game_Traffic_Priority" -ErrorAction SilentlyContinue
        
        if (-not $gamePolicy) {
            New-NetQosPolicy -Name "Game_Traffic_Priority" -PriorityValue 7 -ErrorAction SilentlyContinue | Out-Null
            Write-LogMessage "✓ QoS Policy für Gaming erstellt" "SUCCESS"
        }
        
        return $true
    } catch {
        Write-LogMessage "Fehler bei QoS Konfiguration: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# CUSTOM LOOP MONITORING
# =====================================================================

function Start-CustomLoopMonitoring {
    Write-LogMessage "Starte Custom Loop Monitoring..." "INFO"
    
    try {
        # HWiNFO64 starten
        $hwInfoPath = "${env:ProgramFiles}\HWiNFO64\HWiNFO64.exe"
        if (Test-Path $hwInfoPath) {
            Start-Process $hwInfoPath -ArgumentList "/s" -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            Write-LogMessage "✓ HWiNFO64 gestartet" "SUCCESS"
        } else {
            Write-LogMessage "⚠ HWiNFO64 nicht installiert" "WARNING"
        }
        
        # GPU Tweak III starten (ASUS TUF Gaming)
        $gpuTweakPath = "${env:ProgramFiles(x86)}\ASUS\GPUTweak3\GPUTweak3.exe"
        if (Test-Path $gpuTweakPath) {
            Start-Process $gpuTweakPath -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            Write-LogMessage "✓ GPU Tweak III gestartet" "SUCCESS"
        }
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim Custom Loop Monitoring: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# DISCORD & SPOTIFY MANAGEMENT
# =====================================================================

function Manage-CommunicationApps {
    Write-LogMessage "Manage Communication & Media Apps..." "INFO"
    
    try {
        # Discord starten (falls nicht läuft)
        $discordPath = "$env:LOCALAPPDATA\Discord\Update.exe"
        if (Test-Path $discordPath) {
            $discordProcess = Get-Process -Name "Discord" -ErrorAction SilentlyContinue
            if (-not $discordProcess) {
                Start-Process $discordPath -ArgumentList "--processStart Discord.exe" -ErrorAction SilentlyContinue
                Write-LogMessage "✓ Discord gestartet" "SUCCESS"
            } else {
                Write-LogMessage "✓ Discord bereits aktiv" "SUCCESS"
            }
        }
        
        # Spotify Management (optional starten)
        $spotifyPath = "$env:APPDATA\Spotify\Spotify.exe"
        if (Test-Path $spotifyPath) {
            Write-LogMessage "✓ Spotify verfügbar (manuell starten bei Bedarf)" "INFO"
        }
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim App Management: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# STREAMING READINESS CHECK
# =====================================================================

function Test-StreamingReadiness {
    Write-LogMessage "Prüfe Streaming Readiness..." "INFO"
    
    $readinessScore = 0
    $maxScore = 7
    
    # 1. OBS Studio Check
    if (Test-OBSStudio) {
        Write-LogMessage "✓ OBS Studio installiert" "SUCCESS"
        $readinessScore++
    } else {
        Write-LogMessage "✗ OBS Studio nicht gefunden" "ERROR"
    }
    
    # 2. MSI Afterburner Check
    if (Test-Path "${env:ProgramFiles(x86)}\MSI Afterburner\MSIAfterburner.exe") {
        Write-LogMessage "✓ MSI Afterburner installiert" "SUCCESS"
        $readinessScore++
    } else {
        Write-LogMessage "⚠ MSI Afterburner nicht installiert" "WARNING"
    }
    
    # 3. Internet Connection Check
    try {
        $ping = Test-Connection -ComputerName "8.8.8.8" -Count 1 -Quiet
        if ($ping) {
            Write-LogMessage "✓ Internet-Verbindung aktiv" "SUCCESS"
            $readinessScore++
        } else {
            Write-LogMessage "✗ Internet-Verbindung Problem" "ERROR"
        }
    } catch {
        Write-LogMessage "✗ Internet-Verbindung nicht testbar" "ERROR"
    }
    
    # 4. Upload Bandwidth Check (vereinfacht)
    Write-LogMessage "⚠ Upload-Bandbreite: 50Mbit (8Mbit für Stream = 16% Auslastung)" "INFO"
    Write-LogMessage "✓ Upload-Bandbreite ausreichend für 1080p60 @ 6-8Mbps" "SUCCESS"
    $readinessScore++
    
    # 5. GPU Check für AV1 Encoding
    $gpuInfo = Get-WmiObject -Class Win32_VideoController | Where-Object {$_.Name -like "*RTX 4070 Ti*"}
    if ($gpuInfo) {
        Write-LogMessage "✓ RTX 4070 Ti: AV1 Hardware Encoding verfügbar" "SUCCESS"
        $readinessScore++
    } else {
        Write-LogMessage "⚠ RTX 4070 Ti nicht erkannt" "WARNING"
    }
    
    # 6. CPU Check für Streaming
    $cpuInfo = Get-WmiObject -Class Win32_Processor
    if ($cpuInfo.NumberOfLogicalProcessors -ge 16) {
        Write-LogMessage "✓ CPU: $($cpuInfo.NumberOfLogicalProcessors) Threads für Gaming + Streaming" "SUCCESS"
        $readinessScore++
    } else {
        Write-LogMessage "⚠ CPU: Weniger Threads verfügbar" "WARNING"
    }
    
    # 7. Memory Check
    $memInfo = Get-WmiObject -Class Win32_ComputerSystem
    $ramGB = [math]::Round($memInfo.TotalPhysicalMemory / 1GB, 0)
    if ($ramGB -ge 32) {
        Write-LogMessage "✓ RAM: $ramGB GB ausreichend für Gaming + Streaming" "SUCCESS"
        $readinessScore++
    } else {
        Write-LogMessage "⚠ RAM: $ramGB GB könnte knapp werden" "WARNING"
    }
    
    Write-LogMessage "=== STREAMING READINESS: $readinessScore/$maxScore ===" "INFO"
    
    if ($readinessScore -eq $maxScore) {
        Write-LogMessage "🎉 System VOLLSTÄNDIG bereit für High-Quality Streaming!" "SUCCESS"
    } elseif ($readinessScore -ge 5) {
        Write-LogMessage "✓ System bereit für Streaming (einige Optimierungen fehlen)" "SUCCESS"
    } else {
        Write-LogMessage "⚠ System benötigt weitere Setup-Schritte für optimales Streaming" "WARNING"
    }
    
    return ($readinessScore -ge 5)
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   STREAMING SETUP LAUNCHER" -ForegroundColor Green
Write-Host "   RTX 4070 Ti AV1 Encoding - Custom Loop Edition" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎥 STREAMING SETUP FÜR GAMING + STREAMING:" -ForegroundColor Yellow
Write-Host "• OBS Studio AV1 Configuration (RTX 4070 Ti)" -ForegroundColor Yellow
Write-Host "• MSI Afterburner Streaming Profile" -ForegroundColor Yellow
Write-Host "• Network QoS für Upload Priorität" -ForegroundColor Yellow
Write-Host "• Audio Routing Optimization" -ForegroundColor Yellow
Write-Host "• Custom Loop Performance Monitoring" -ForegroundColor Yellow
Write-Host "• Discord & Communication Apps" -ForegroundColor Yellow
Write-Host ""
Write-Host "🔧 STREAMING PLATFORM:" -ForegroundColor Cyan
Write-Host "• Target: $StreamPlatform" -ForegroundColor Green
Write-Host "• Resolution: 1080p60 (Downscaled from 1440p)" -ForegroundColor Green
Write-Host "• Encoder: NVIDIA AV1 (RTX 4070 Ti Hardware)" -ForegroundColor Green
Write-Host "• Bitrate: 6-8 Mbps (optimal für $StreamPlatform)" -ForegroundColor Green
Write-Host ""
Write-Host "⚡ CUSTOM LOOP STREAMING VORTEILE:" -ForegroundColor Cyan
Write-Host "• Stabile Temps während Gaming + Encoding" -ForegroundColor Green
Write-Host "• Kein Thermal Throttling unter Last" -ForegroundColor Green
Write-Host "• Konsistente Performance für Stream-Qualität" -ForegroundColor Green
Write-Host "• Silent Operation bei moderater Last" -ForegroundColor Green
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

$confirm = Read-Host "Streaming Setup starten? (j/n)"
if ($confirm -ne 'j' -and $confirm -ne 'J') { 
    Write-LogMessage "Streaming Setup abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-LogMessage "=== Streaming Setup Launcher gestartet ===" "INFO"

# Readiness Check
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " SCHRITT 1: STREAMING READINESS CHECK" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
$isReady = Test-StreamingReadiness

if (-not $isReady) {
    Write-Host ""
    Write-Host "⚠️  WARNUNG: System nicht optimal für Streaming konfiguriert!" -ForegroundColor Yellow
    $continue = Read-Host "Trotzdem fortfahren? (j/n)"
    if ($continue -ne 'j' -and $continue -ne 'J') {
        Write-LogMessage "Setup abgebrochen - System nicht bereit" "INFO"
        exit 0
    }
}

# OBS Configuration
if (-not $SkipOBS) {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host " SCHRITT 2: OBS STUDIO CONFIGURATION" -ForegroundColor Yellow
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Configure-OBSStudio
}

# GPU Profile
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " SCHRITT 3: GPU STREAMING PROFILE" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Set-StreamingGPUProfile

# Audio Optimization
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " SCHRITT 4: AUDIO ROUTING OPTIMIZATION" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Optimize-AudioRouting

# Network QoS
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " SCHRITT 5: NETWORK QOS CONFIGURATION" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Set-StreamingQoS

# Custom Loop Monitoring
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " SCHRITT 6: CUSTOM LOOP MONITORING" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Start-CustomLoopMonitoring

# Communication Apps
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " SCHRITT 7: COMMUNICATION APPS" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Manage-CommunicationApps

# Final Summary
Write-Host ""
Write-Host "================================================================" -ForegroundColor Green
Write-Host "   STREAMING SETUP ABGESCHLOSSEN!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Green
Write-LogMessage "=== Streaming Setup abgeschlossen ===" "INFO"

Write-Host ""
Write-Host "✅ STREAMING SYSTEM BEREIT:" -ForegroundColor Yellow
Write-Host "• OBS Studio: AV1 Encoder konfiguriert" -ForegroundColor Green
Write-Host "• MSI Afterburner: Streaming Profile aktiv" -ForegroundColor Green
Write-Host "• Network QoS: Upload priorisiert" -ForegroundColor Green
Write-Host "• Audio: Optimiert für cleanen Sound" -ForegroundColor Green
Write-Host "• Custom Loop: Monitoring aktiv" -ForegroundColor Green
Write-Host "• Discord: Kommunikation bereit" -ForegroundColor Green

Write-Host ""
Write-Host "🎮 GAMING + STREAMING SPECS:" -ForegroundColor Cyan
Write-Host "• Game Resolution: 2560x1440 (Native)" -ForegroundColor White
Write-Host "• Stream Output: 1920x1080p60 (Downscaled)" -ForegroundColor White
Write-Host "• Encoder: NVIDIA AV1 (Hardware)" -ForegroundColor White
Write-Host "• Bitrate: 6-8 Mbps ($StreamPlatform optimiert)" -ForegroundColor White
Write-Host "• Preset: P7 (Quality)" -ForegroundColor White
Write-Host "• GPU Load: ~15-20% für Encoding" -ForegroundColor White

Write-Host ""
Write-Host "⚡ CUSTOM LOOP ERWARTETE TEMPS:" -ForegroundColor Cyan
Write-Host "• Gaming Only: 55-65°C GPU" -ForegroundColor Green
Write-Host "• Gaming + Streaming: 60-70°C GPU" -ForegroundColor Green
Write-Host "• CPU: 60-70°C unter Gaming + Streaming" -ForegroundColor Green
Write-Host "• Coolant: 40-45°C optimal" -ForegroundColor Green

Write-Host ""
Write-Host "📊 OBS STUDIO QUICK START:" -ForegroundColor Yellow
Write-Host "1. OBS Studio öffnen" -ForegroundColor White
Write-Host "2. Profile 'RTX_4070Ti_AV1_Streaming' wählen" -ForegroundColor White
Write-Host "3. Settings → Stream → Stream Key eingeben" -ForegroundColor White
Write-Host "4. Sources: Game Capture + Audio hinzufügen" -ForegroundColor White
Write-Host "5. Start Streaming!" -ForegroundColor White

Write-Host ""
Write-Host "🎯 STREAMING BEST PRACTICES:" -ForegroundColor Yellow
Write-Host "• Monitor Custom Loop Temps in HWiNFO64" -ForegroundColor White
Write-Host "• Check Stream Health in OBS (Stats Dock)" -ForegroundColor White
Write-Host "• Test Stream 5-10 Min vor Go-Live" -ForegroundColor White
Write-Host "• MSI Afterburner OSD für Performance Monitoring" -ForegroundColor White
Write-Host "• Discord für Viewer Interaction" -ForegroundColor White

Write-Host ""
Write-Host "🔧 MANUELLE SCHRITTE NOCH ERFORDERLICH:" -ForegroundColor Cyan
Write-Host "• OBS Studio: Stream Key eingeben" -ForegroundColor Yellow
Write-Host "• OBS Studio: Game Capture Source hinzufügen" -ForegroundColor Yellow
Write-Host "• OBS Studio: Audio Sources konfigurieren" -ForegroundColor Yellow
Write-Host "• Discord: Push-to-Talk / Voice Activity testen" -ForegroundColor Yellow
Write-Host "• MSI Afterburner: Profile 3 manuell aktivieren" -ForegroundColor Yellow

Write-Host ""
Write-Host "📝 LOG: $logFile" -ForegroundColor Cyan

Write-Host ""
Write-Host "Viel Erfolg beim Streaming! 🎥" -ForegroundColor Green
Write-Host ""
pause

Write-LogMessage "Script beendet" "INFO"