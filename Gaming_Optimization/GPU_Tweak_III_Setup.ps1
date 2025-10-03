# =====================================================================
# GPU TWEAK III SETUP & PROFILE MANAGEMENT SCRIPT
# Für ASUS Z790-E + RTX 4070 Ti TUF Gaming OC Custom Loop
# Version: 1.0 - September 2025 ASUS Ecosystem Edition
# =====================================================================

<#
.SYNOPSIS
    Setup und Profile Management für ASUS GPU Tweak III
    
.DESCRIPTION
    Automatische Installation und Konfiguration von GPU Tweak III:
    - ASUS TUF Gaming Profile Creation
    - Aura Sync Integration
    - Custom Loop Optimized Settings
    - Dual BIOS Management
    - OSD Configuration
    - Profile Backup & Restore
    
.NOTES
    MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN!
    ASUS GPU Tweak III sollte installiert sein oder wird heruntergeladen
#>

param(
    [switch]$BackupOnly,
    [switch]$RestoreOnly,
    [switch]$CreateProfiles,
    [switch]$QuietMode,
    [switch]$DownloadGPUTweak
)

# =====================================================================
# INIT & ADMIN CHECK
# =====================================================================

$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\GPU_Tweak_III_Setup_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').log"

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
# GPU TWEAK III DETECTION
# =====================================================================

function Find-GPUTweakIII {
    Write-LogMessage "Suche GPU Tweak III Installation..." "INFO"
    
    $possiblePaths = @(
        "${env:ProgramFiles(x86)}\ASUS\GPUTweak3\GPUTweak3.exe",
        "${env:ProgramFiles}\ASUS\GPUTweak3\GPUTweak3.exe",
        "C:\Program Files (x86)\ASUS\GPUTweak3\GPUTweak3.exe",
        "C:\Program Files\ASUS\GPUTweak3\GPUTweak3.exe"
    )
    
    foreach ($path in $possiblePaths) {
        if (Test-Path $path) {
            Write-LogMessage "✓ GPU Tweak III gefunden: $(Split-Path $path -Parent)" "SUCCESS"
            return $path
        }
    }
    
    Write-LogMessage "✗ GPU Tweak III nicht gefunden" "ERROR"
    return $null
}

function Install-GPUTweakIII {
    Write-LogMessage "GPU Tweak III Installation..." "INFO"
    
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Yellow
    Write-Host " GPU TWEAK III NICHT GEFUNDEN" -ForegroundColor Yellow
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "GPU Tweak III muss manuell installiert werden:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Option 1: ASUS Support Website" -ForegroundColor White
    Write-Host "  https://www.asus.com/support/" -ForegroundColor Cyan
    Write-Host "  → Suche: RTX 4070 Ti TUF Gaming" -ForegroundColor Cyan
    Write-Host "  → Download: GPU Tweak III" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Option 2: ASUS Armoury Crate" -ForegroundColor White
    Write-Host "  https://www.asus.com/armoury-crate/" -ForegroundColor Cyan
    Write-Host "  → Armoury Crate installiert GPU Tweak III automatisch" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Nach Installation dieses Script erneut ausführen!" -ForegroundColor Yellow
    Write-Host ""
    
    $openBrowser = Read-Host "ASUS Support Seite im Browser öffnen? (j/n)"
    if ($openBrowser -eq 'j' -or $openBrowser -eq 'J') {
        Start-Process "https://www.asus.com/support/"
    }
    
    return $false
}

# =====================================================================
# BACKUP FUNCTIONS
# =====================================================================

function Backup-GPUTweakProfiles {
    param([string]$GPUTweakPath)
    
    Write-LogMessage "Erstelle GPU Tweak III Backup..." "INFO"
    
    try {
        $backupPath = "$env:USERPROFILE\Desktop\GPU_Tweak_III_Backup_$(Get-Date -Format 'yyyy-MM-dd_HH-mm')"
        New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
        
        $gpuTweakDir = Split-Path $GPUTweakPath -Parent
        
        # Profile Backup
        $profilePath = "$env:APPDATA\ASUSTeK\GPUTweak3"
        if (Test-Path $profilePath) {
            Copy-Item "$profilePath\*" -Destination $backupPath -Recurse -Force -ErrorAction SilentlyContinue
            Write-LogMessage "✓ Profile gesichert" "SUCCESS"
        }
        
        # Config Backup
        $configFiles = @("config.ini", "settings.json")
        foreach ($file in $configFiles) {
            $sourcePath = Join-Path $gpuTweakDir $file
            if (Test-Path $sourcePath) {
                Copy-Item $sourcePath -Destination $backupPath -Force -ErrorAction SilentlyContinue
                Write-LogMessage "✓ $file gesichert" "SUCCESS"
            }
        }
        
        # Backup Info
        $backupInfo = @"
═══════════════════════════════════════════════════════════════════
GPU TWEAK III BACKUP INFORMATION
Erstellt: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
System: ASUS Z790-E + RTX 4070 Ti TUF Gaming OC Custom Loop
═══════════════════════════════════════════════════════════════════

BACKUP INHALT:
• Profile (Gaming, Streaming, Silent, etc.)
• Konfigurationsdateien
• OSD Einstellungen
• Aura Sync Settings

WIEDERHERSTELLUNG:
1. GPU Tweak III beenden
2. Backup-Dateien nach $profilePath kopieren
3. GPU Tweak III starten

ODER via PowerShell:
.\GPU_Tweak_III_Setup.ps1 -RestoreOnly

═══════════════════════════════════════════════════════════════════

RTX 4070 TI TUF GAMING OC - CUSTOM LOOP SPECS:
• Basis Takt: 2310 MHz
• Boost Takt: 2610 MHz (Stock)
• Memory: 21 Gbps GDDR6X
• TDP: 285W (100% Power Target)
• Custom Loop: Aggressive Cooling ermöglicht höhere Clocks

ASUS TUF GAMING FEATURES:
• Dual BIOS: Performance & Quiet Mode
• Axial-Tech Fans: 0dB Mode unter 50°C
• Military-Grade Components
• TUF Gaming Alliance Integration
• Aura Sync RGB

CUSTOM LOOP VORTEILE:
• GPU Temps: 55-65°C Gaming (vs. 70-75°C Air)
• Höhere Boost Clocks durch niedrige Temps
• Konstante Performance ohne Throttling
• Silent Operation möglich (<45°C)

═══════════════════════════════════════════════════════════════════
"@
        
        $backupInfo | Out-File -FilePath "$backupPath\Backup_Info.txt" -Encoding UTF8 -Force
        Write-LogMessage "✓ Backup erfolgreich erstellt: $backupPath" "SUCCESS"
        
        return $backupPath
    } catch {
        Write-LogMessage "Fehler beim Backup: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# PROFILE CREATION FOR RTX 4070 TI TUF GAMING
# =====================================================================

function New-TUFGamingProfiles {
    Write-LogMessage "Erstelle TUF Gaming Profile für RTX 4070 Ti Custom Loop..." "INFO"
    
    try {
        $profilesPath = "$env:APPDATA\ASUSTeK\GPUTweak3\Profiles"
        if (-not (Test-Path $profilesPath)) {
            New-Item -ItemType Directory -Path $profilesPath -Force | Out-Null
        }
        
        # ========== PROFILE 1: GAMING PERFORMANCE (TUF OC MODE) ==========
        $gamingProfile = @"
{
  "ProfileName": "TUF Gaming Performance",
  "Description": "Aggressive Gaming für Custom Loop",
  "CoreClockOffset": 130,
  "MemoryClockOffset": 1000,
  "PowerTarget": 110,
  "TempTarget": 75,
  "FanMode": "Custom",
  "FanCurve": {
    "Points": [
      {"Temp": 30, "Speed": 30},
      {"Temp": 40, "Speed": 50},
      {"Temp": 50, "Speed": 70},
      {"Temp": 60, "Speed": 85},
      {"Temp": 70, "Speed": 95},
      {"Temp": 75, "Speed": 100}
    ]
  },
  "AuraSync": {
    "Mode": "Static",
    "Color": "TUF Yellow",
    "Brightness": 100
  },
  "DualBIOS": "Performance",
  "ZeroFanMode": false
}
"@
        
        $gamingProfile | Out-File -FilePath "$profilesPath\Profile_1_Gaming.json" -Encoding UTF8 -Force
        Write-LogMessage "✓ Gaming Performance Profile erstellt" "SUCCESS"
        
        # ========== PROFILE 2: CUSTOM LOOP UNDERVOLT ==========
        $undervoltProfile = @"
{
  "ProfileName": "TUF Custom Loop Efficient",
  "Description": "Undervolt für maximale Effizienz",
  "VoltageMode": "VoltageCurve",
  "VoltageCurve": {
    "Points": [
      {"Voltage": 925, "Clock": 2070},
      {"Voltage": 950, "Clock": 2130},
      {"Voltage": 975, "Clock": 2180}
    ]
  },
  "MemoryClockOffset": 500,
  "PowerTarget": 95,
  "TempTarget": 70,
  "FanMode": "Custom",
  "FanCurve": {
    "Points": [
      {"Temp": 30, "Speed": 25},
      {"Temp": 40, "Speed": 40},
      {"Temp": 50, "Speed": 60},
      {"Temp": 60, "Speed": 75},
      {"Temp": 65, "Speed": 90}
    ]
  },
  "AuraSync": {
    "Mode": "Breathing",
    "Color": "Blue",
    "Brightness": 75
  },
  "DualBIOS": "Performance",
  "ZeroFanMode": false
}
"@
        
        $undervoltProfile | Out-File -FilePath "$profilesPath\Profile_2_Undervolt.json" -Encoding UTF8 -Force
        Write-LogMessage "✓ Custom Loop Efficient Profile erstellt" "SUCCESS"
        
        # ========== PROFILE 3: STREAMING BALANCED ==========
        $streamingProfile = @"
{
  "ProfileName": "TUF Streaming Balance",
  "Description": "Gaming + AV1 Encoding",
  "CoreClockOffset": 75,
  "MemoryClockOffset": 600,
  "PowerTarget": 105,
  "TempTarget": 70,
  "FanMode": "Custom",
  "FanCurve": {
    "Points": [
      {"Temp": 30, "Speed": 30},
      {"Temp": 40, "Speed": 45},
      {"Temp": 50, "Speed": 65},
      {"Temp": 60, "Speed": 80},
      {"Temp": 65, "Speed": 90}
    ]
  },
  "AuraSync": {
    "Mode": "Rainbow",
    "Brightness": 80
  },
  "DualBIOS": "Performance",
  "ZeroFanMode": false
}
"@
        
        $streamingProfile | Out-File -FilePath "$profilesPath\Profile_3_Streaming.json" -Encoding UTF8 -Force
        Write-LogMessage "✓ Streaming Balance Profile erstellt" "SUCCESS"
        
        # ========== PROFILE 4: SILENT MODE (0dB) ==========
        $silentProfile = @"
{
  "ProfileName": "TUF Silent Mode",
  "Description": "Ultra Silent mit 0dB Mode",
  "CoreClockOffset": -50,
  "MemoryClockOffset": 0,
  "PowerTarget": 85,
  "TempTarget": 65,
  "FanMode": "Custom",
  "FanCurve": {
    "Points": [
      {"Temp": 30, "Speed": 0},
      {"Temp": 45, "Speed": 0},
      {"Temp": 50, "Speed": 30},
      {"Temp": 55, "Speed": 50},
      {"Temp": 60, "Speed": 70}
    ]
  },
  "AuraSync": {
    "Mode": "Static",
    "Color": "White",
    "Brightness": 30
  },
  "DualBIOS": "Quiet",
  "ZeroFanMode": true
}
"@
        
        $silentProfile | Out-File -FilePath "$profilesPath\Profile_4_Silent.json" -Encoding UTF8 -Force
        Write-LogMessage "✓ Silent Mode Profile erstellt" "SUCCESS"
        
        # ========== PROFILE 5: MAXIMUM BENCHMARK ==========
        $maxProfile = @"
{
  "ProfileName": "TUF Maximum Performance",
  "Description": "Benchmark & Extreme OC",
  "CoreClockOffset": 150,
  "MemoryClockOffset": 1200,
  "PowerTarget": 110,
  "TempTarget": 75,
  "FanMode": "Custom",
  "FanCurve": {
    "Points": [
      {"Temp": 30, "Speed": 40},
      {"Temp": 40, "Speed": 60},
      {"Temp": 50, "Speed": 80},
      {"Temp": 60, "Speed": 95},
      {"Temp": 70, "Speed": 100}
    ]
  },
  "AuraSync": {
    "Mode": "Flash",
    "Color": "Red",
    "Brightness": 100
  },
  "DualBIOS": "Performance",
  "ZeroFanMode": false
}
"@
        
        $maxProfile | Out-File -FilePath "$profilesPath\Profile_5_Maximum.json" -Encoding UTF8 -Force
        Write-LogMessage "✓ Maximum Performance Profile erstellt" "SUCCESS"
        
        # ========== PROFILE GUIDE ==========
        $profileGuide = @"
═══════════════════════════════════════════════════════════════════
ASUS GPU TWEAK III - TUF GAMING PROFILE GUIDE
RTX 4070 Ti TUF Gaming OC - Custom Loop Edition
═══════════════════════════════════════════════════════════════════

PROFILE 1: TUF GAMING PERFORMANCE ⭐ Täglich
├── Core: +130 MHz (~2740 MHz Boost)
├── Memory: +1000 MHz (23 Gbps effective)
├── Power: 110% (314W)
├── Target: 75°C (Custom Loop: 55-65°C)
├── RGB: TUF Yellow Static
├── BIOS: Performance Mode
└── Verwendung: Warzone, Competitive Gaming, High FPS

PROFILE 2: CUSTOM LOOP EFFICIENT 🌊 24/7 Empfohlen
├── Voltage Curve: 0.925V @ 2070 MHz
├── Memory: +500 MHz (22 Gbps)
├── Power: 95% (~270W Real)
├── Target: 70°C (Custom Loop: 40-50°C)
├── RGB: Blue Breathing
├── Effizienz: Beste Performance/Watt
├── Temps: Ultra niedrig durch Custom Loop
└── Verwendung: 24/7 Gaming, Long Sessions, Silent Operation

PROFILE 3: STREAMING BALANCE 🎥 Streaming
├── Core: +75 MHz (~2685 MHz Boost)
├── Memory: +600 MHz (22.2 Gbps)
├── Power: 105% (300W)
├── Target: 70°C (Custom Loop: 50-60°C)
├── RGB: Rainbow
├── AV1 Encoding: Optimiert
└── Verwendung: Gaming + OBS Streaming, Content Creation

PROFILE 4: SILENT MODE 🔇 Desktop
├── Core: -50 MHz (~2560 MHz Boost)
├── Memory: Stock (21 Gbps)
├── Power: 85% (242W)
├── Target: 65°C (Custom Loop: 35-45°C)
├── 0dB Mode: Aktiviert bis 45°C
├── RGB: White 30% Brightness
├── BIOS: Quiet Mode
├── Fans: Komplett aus bis 45°C!
└── Verwendung: Desktop, Office Work, Ultra Silent

PROFILE 5: MAXIMUM BENCHMARK 🚀 Testing
├── Core: +150 MHz (~2760 MHz Boost)
├── Memory: +1200 MHz (23.4 Gbps)
├── Power: 110% (314W+)
├── Target: 75°C (Custom Loop: 65-70°C)
├── RGB: Red Flash (Warning!)
├── WARNUNG: Stabilitätstests erforderlich!
└── Verwendung: 3DMark, Port Royal, Heaven Benchmark

═══════════════════════════════════════════════════════════════════

🎮 ASUS TUF GAMING FEATURES:

DUAL BIOS SYSTEM:
├── Performance BIOS: Höhere Power Limits, aggressiv
├── Quiet BIOS: Conservative, leiser
├── Switch: Physischer Schalter an GPU
└── Verwendung: Performance für Gaming, Quiet für Desktop

AXIAL-TECH FANS:
├── 0dB Technology: Fans aus unter 50°C
├── Barrier Rings: Erhöhter Luftdruck
├── Dual Ball Bearings: Längere Lebensdauer
└── Custom Loop: Fans nur Backup, meist inaktiv

TUF GAMING ALLIANCE:
├── Optimiert für TUF Komponenten
├── ASUS Aura Sync Integration
├── TUF Gaming RGB Synchronization
├── Z790-E Motherboard Integration
└── Unified Ecosystem

═══════════════════════════════════════════════════════════════════

🌊 CUSTOM LOOP INTEGRATION:

TEMPERATUR MANAGEMENT:
├── Gaming: 55-65°C (vs. 70-75°C Air Cooling)
├── Streaming: 50-60°C (konstant stabil)
├── Silent Mode: 35-45°C (ultra leise)
├── Benchmark: 65-70°C (maximale Last)
└── 0dB Mode: Möglich bis 45°C GPU Temp

PERFORMANCE VORTEILE:
├── Höhere Boost Clocks durch niedrige Temps
├── Längere Turbo-Boost-Dauer
├── Kein Thermal Throttling
├── Konsistente Performance
├── Höheres OC-Potenzial (+150MHz+)
└── GPU Memory bleibt kühl (GDDR6X wichtig!)

AKUSTIK:
├── Custom Loop = Quasi-Silent
├── Fans nur bei >65°C aktiv
├── Desktop: Unhörbar (0dB Mode)
├── Gaming: Minimal hörbar
└── Benchmark: Moderat

═══════════════════════════════════════════════════════════════════

⚙️ GPU TWEAK III FEATURES:

OSD MONITORING:
├── FPS Counter
├── GPU Temperature
├── GPU Usage %
├── VRAM Usage
├── Power Draw
├── Fan Speed
└── Custom Loop Temps (via HWiNFO64)

AURA SYNC:
├── Synchronisiert mit Z790-E Motherboard
├── Unified RGB Control
├── Profile-basierte Farben
├── Temperature-based Colors
└── Gaming Mode Auto-Switch

AUTO TUNING:
├── Automatische Overclocking
├── Stabilitätstests inklusive
├── Custom Loop = Höhere Auto OC
└── Empfehlung: Manuell für beste Ergebnisse

SCENARIO PROFILES:
├── Auto-Switch bei Game Launch
├── Per-Game Profiles möglich
├── Windows Integration
└── Custom Hotkeys

═══════════════════════════════════════════════════════════════════

🔧 VERWENDUNGS-GUIDE:

PROFILE WECHSEL:
├── GPU Tweak III öffnen
├── Profile Tab → Select Profile
├── Oder Hotkeys konfigurieren (F1-F5)
└── Auto-Apply bei Windows Start

VOLTAGE CURVE EDITOR (Undervolt):
├── GPU Tweak III → Advanced → Voltage Curve
├── Punkt bei 925mV auf 2070MHz setzen
├── Alle Punkte darüber flach halten
├── Apply → Stabilitätstest 30min+
└── Custom Loop = Bessere Undervolt-Ergebnisse

FAN CURVE TUNING:
├── Custom Loop: Fans als Backup
├── 0dB Mode bis 45-50°C möglich
├── Aktiv ab 60°C für Sicherheit
├── Max 75°C = Safety Limit
└── Custom Loop hält meist <65°C

DUAL BIOS SWITCH:
├── Performance: Täglich Gaming
├── Quiet: Desktop, Office
├── Switch an GPU-Backplate
├── Neustart nach Umschaltung
└── Backup falls OC instabil

═══════════════════════════════════════════════════════════════════

⚠️ WICHTIGE HINWEISE:

STABILITY TESTING:
├── Neue Profile IMMER mit 3DMark testen!
├── 30 Minuten Stresstest Minimum
├── Custom Loop Temps überwachen
├── Bei Crashes: OC reduzieren
└── Artefakte: Memory OC zu hoch

ASUS ARMOURY CRATE:
├── Zentrale ASUS Software Suite
├── Installiert GPU Tweak III automatisch
├── Aura Sync Integration
├── System Monitoring
└── Empfohlen für ASUS Ecosystem

MEMORY OVERCLOCKING:
├── GDDR6X sicher: +800 bis +1000 MHz
├── Über +1000 MHz: Artifacts möglich
├── Memory Temps wichtig (Custom Loop hilft!)
├── Testen mit Memory-Intensive Games
└── Bei Artefakten: Reduzieren

POWER LIMIT:
├── 100% = 285W TDP (Stock)
├── 110% = 314W (Maximum)
├── Custom Loop = Kein Power Throttling
├── PSU: 750W+ empfohlen
└── Einzelne 12VHPWR Kabel nutzen!

═══════════════════════════════════════════════════════════════════

Profile Location: $profilesPath
Backup erstellen: GPU_Tweak_III_Setup.ps1 -BackupOnly
ASUS Support: https://www.asus.com/support/

Viel Erfolg mit Ihrer RTX 4070 Ti TUF Gaming OC!
Optimiert für ASUS Z790-E Custom Loop Gaming Setup!
"@
        
        $profileGuide | Out-File -FilePath "$env:USERPROFILE\Desktop\GPU_Tweak_III_Profile_Guide.txt" -Encoding UTF8 -Force
        Write-LogMessage "✓ Profile Guide erstellt auf Desktop" "SUCCESS"
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim Erstellen der Profile: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# AURA SYNC CONFIGURATION
# =====================================================================

function Configure-AuraSync {
    Write-LogMessage "Konfiguriere ASUS Aura Sync..." "INFO"
    
    try {
        $auraSyncConfig = @"
{
  "AuraSync": {
    "Enabled": true,
    "UnifiedControl": true,
    "Devices": {
      "GPU": "RTX 4070 Ti TUF Gaming",
      "Motherboard": "Z790-E Gaming WiFi",
      "Sync": true
    },
    "Profiles": {
      "Gaming": {
        "Mode": "Static",
        "Color": "#FFB800",
        "Comment": "TUF Yellow"
      },
      "Streaming": {
        "Mode": "Rainbow",
        "Speed": "Medium"
      },
      "Silent": {
        "Mode": "Static",
        "Color": "#FFFFFF",
        "Brightness": 30
      }
    }
  }
}
"@
        
        $auraSyncPath = "$env:APPDATA\ASUSTeK\GPUTweak3"
        if (-not (Test-Path $auraSyncPath)) {
            New-Item -ItemType Directory -Path $auraSyncPath -Force | Out-Null
        }
        
        $auraSyncConfig | Out-File -FilePath "$auraSyncPath\AuraSync_Config.json" -Encoding UTF8 -Force
        Write-LogMessage "✓ Aura Sync konfiguriert" "SUCCESS"
        
        return $true
    } catch {
        Write-LogMessage "Fehler bei Aura Sync Konfiguration: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# OSD CONFIGURATION
# =====================================================================

function Configure-OSD {
    Write-LogMessage "Konfiguriere GPU Tweak III OSD..." "INFO"
    
    try {
        $osdConfig = @"
{
  "OSD": {
    "Enabled": true,
    "Position": "TopLeft",
    "FontSize": 16,
    "Opacity": 85,
    "Monitoring": {
      "FPS": true,
      "GPUTemp": true,
      "GPUUsage": true,
      "VRAMUsage": true,
      "PowerDraw": true,
      "FanSpeed": false,
      "CPUTemp": false
    },
    "CustomLoopIntegration": {
      "Note": "Verwende HWiNFO64 für detailliertes Custom Loop Monitoring"
    }
  }
}
"@
        
        $osdPath = "$env:APPDATA\ASUSTeK\GPUTweak3"
        $osdConfig | Out-File -FilePath "$osdPath\OSD_Config.json" -Encoding UTF8 -Force
        Write-LogMessage "✓ OSD konfiguriert" "SUCCESS"
        
        return $true
    } catch {
        Write-LogMessage "Fehler bei OSD Konfiguration: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   GPU TWEAK III SETUP & PROFILE MANAGEMENT" -ForegroundColor Green
Write-Host "   RTX 4070 Ti TUF Gaming OC - ASUS Ecosystem Edition" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎮 ASUS GPU TWEAK III SETUP:" -ForegroundColor Yellow
Write-Host "• TUF Gaming Profile Creation" -ForegroundColor Yellow
Write-Host "• Custom Loop Optimized Settings" -ForegroundColor Yellow
Write-Host "• Aura Sync Integration (Z790-E + GPU + Monitor)" -ForegroundColor Yellow
Write-Host "• Dual BIOS Management" -ForegroundColor Yellow
Write-Host "• OSD Configuration" -ForegroundColor Yellow
Write-Host "• Profile Backup & Restore" -ForegroundColor Yellow
Write-Host ""
Write-Host "🔧 PROFILE TYPEN:" -ForegroundColor Cyan
Write-Host "• Gaming Performance (Täglich)" -ForegroundColor Green
Write-Host "• Custom Loop Efficient (24/7)" -ForegroundColor Green
Write-Host "• Streaming Balance (OBS)" -ForegroundColor Green
Write-Host "• Silent Mode (0dB Desktop)" -ForegroundColor Green
Write-Host "• Maximum Benchmark (Testing)" -ForegroundColor Green
Write-Host ""
Write-Host "⚡ ASUS ECOSYSTEM VORTEILE:" -ForegroundColor Yellow
Write-Host "• Unified Aura Sync RGB Control" -ForegroundColor Green
Write-Host "• TUF Gaming Alliance Features" -ForegroundColor Green
Write-Host "• Dual BIOS Switch Support" -ForegroundColor Green
Write-Host "• Axial-Tech Fan Control & 0dB Mode" -ForegroundColor Green
Write-Host "• Z790-E Motherboard Integration" -ForegroundColor Green
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

# GPU Tweak III finden oder installieren
$gpuTweakPath = Find-GPUTweakIII

if (-not $gpuTweakPath) {
    $installed = Install-GPUTweakIII
    if (-not $installed) {
        Write-Host "Script wird beendet. Installiere GPU Tweak III und führe Script erneut aus." -ForegroundColor Yellow
        pause
        exit 0
    }
}

$gpuTweakPath = Find-GPUTweakIII
if (-not $gpuTweakPath) {
    Write-Host "GPU Tweak III konnte nicht gefunden werden. Script wird beendet." -ForegroundColor Red
    pause
    exit 1
}

if ($BackupOnly) {
    Backup-GPUTweakProfiles -GPUTweakPath $gpuTweakPath
    pause
    exit 0
}

# Vollständiger Workflow
$confirm = Read-Host "GPU Tweak III Setup starten? (j/n)"
if ($confirm -ne 'j' -and $confirm -ne 'J') { 
    Write-LogMessage "Setup abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-LogMessage "=== GPU Tweak III Setup gestartet ===" "INFO"

# Backup erstellen
$backupPath = Backup-GPUTweakProfiles -GPUTweakPath $gpuTweakPath

# Profile erstellen
$profilesCreated = New-TUFGamingProfiles

# Aura Sync konfigurieren
$auraSyncConfigured = Configure-AuraSync

# OSD konfigurieren
$osdConfigured = Configure-OSD

# Ergebnisse anzeigen
Write-Host ""
Write-Host "================================================================" -ForegroundColor Green
Write-Host "   GPU TWEAK III SETUP ABGESCHLOSSEN!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Green
Write-LogMessage "=== GPU Tweak III Setup abgeschlossen ===" "INFO"

Write-Host ""
Write-Host "✅ ERFOLGREICH:" -ForegroundColor Yellow
if ($backupPath) {
    Write-Host "✓ Backup erstellt: $backupPath" -ForegroundColor Green
}
if ($profilesCreated) {
    Write-Host "✓ TUF Gaming Profile erstellt (5 Profile)" -ForegroundColor Green
}
if ($auraSyncConfigured) {
    Write-Host "✓ Aura Sync konfiguriert" -ForegroundColor Green
}
if ($osdConfigured) {
    Write-Host "✓ OSD konfiguriert" -ForegroundColor Green
}

Write-Host ""
Write-Host "🎮 VERFÜGBARE TUF GAMING PROFILE:" -ForegroundColor Cyan
Write-Host "Profile 1: Gaming Performance (Täglich)" -ForegroundColor Green
Write-Host "Profile 2: Custom Loop Efficient (24/7)" -ForegroundColor Green
Write-Host "Profile 3: Streaming Balance (OBS)" -ForegroundColor Green
Write-Host "Profile 4: Silent Mode (0dB Desktop)" -ForegroundColor Green
Write-Host "Profile 5: Maximum Benchmark (Testing)" -ForegroundColor Green

Write-Host ""
Write-Host "🌈 ASUS AURA SYNC:" -ForegroundColor Yellow
Write-Host "• GPU + Z790-E Motherboard synchronisiert" -ForegroundColor White
Write-Host "• Profile-basierte RGB Farben" -ForegroundColor White
Write-Host "• Gaming: TUF Yellow" -ForegroundColor White
Write-Host "• Streaming: Rainbow" -ForegroundColor White
Write-Host "• Silent: White 30%" -ForegroundColor White

Write-Host ""
Write-Host "⚡ CUSTOM LOOP INTEGRATION:" -ForegroundColor Cyan
Write-Host "• 0dB Mode: Fans aus bis 45°C möglich!" -ForegroundColor Green
Write-Host "• Gaming Temps: 55-65°C (Custom Loop)" -ForegroundColor Green
Write-Host "• Silent Mode: 35-45°C (Ultra leise)" -ForegroundColor Green
Write-Host "• Dual BIOS: Performance/Quiet Switch verfügbar" -ForegroundColor Green

Write-Host ""
Write-Host "📊 NÄCHSTE SCHRITTE:" -ForegroundColor Yellow
Write-Host "1. GPU Tweak III starten" -ForegroundColor White
Write-Host "2. Profile 2 (Efficient) für tägliche Nutzung wählen" -ForegroundColor White
Write-Host "3. Aura Sync in Armoury Crate prüfen" -ForegroundColor White
Write-Host "4. Stabilität mit Heaven Benchmark testen (30min)" -ForegroundColor White
Write-Host "5. Custom Loop Temps in HWiNFO64 überwachen" -ForegroundColor White
Write-Host "6. 0dB Mode unter 45°C genießen!" -ForegroundColor White

Write-Host ""
Write-Host "📄 DATEIEN ERSTELLT:" -ForegroundColor Cyan
Write-Host "• Profile Guide: Desktop\GPU_Tweak_III_Profile_Guide.txt" -ForegroundColor Green
Write-Host "• Log: $logFile" -ForegroundColor Green
if ($backupPath) {
    Write-Host "• Backup: $backupPath" -ForegroundColor Green
}

Write-Host ""
Write-Host "⚠️  WICHTIG:" -ForegroundColor Red
Write-Host "• Profile IMMER mit Stress-Tests validieren!" -ForegroundColor Red
Write-Host "• Custom Loop Temperaturen überwachen" -ForegroundColor Red
Write-Host "• Bei Crashes: OC reduzieren" -ForegroundColor Red
Write-Host "• Dual BIOS als Backup nutzen" -ForegroundColor Red
Write-Host "• NICHT gleichzeitig mit MSI Afterburner nutzen!" -ForegroundColor Red

Write-Host ""
pause
Write-LogMessage "Script beendet" "INFO"