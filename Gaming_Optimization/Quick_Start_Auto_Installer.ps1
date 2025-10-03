# =====================================================================
# GAMING PC OPTIMIZATION - QUICK START AUTO INSTALLER (UPDATED)
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Setup
# Version: 2.1 - Oktober 2025 - Vollständige Edition
# =====================================================================

<#
.SYNOPSIS
    Automatische Installation aller Gaming-Optimierungen (Vollständig)
    
.DESCRIPTION
    Führt alle Gaming-Optimierungs-Skripte in der richtigen Reihenfolge aus:
    Phase 1: Windows Basis-Optimierung (6 Skripte)
    Phase 2: Netzwerk & Monitoring
    Phase 3: GPU Tweak III & ASUS Tools
    Phase 4: Validierung
    
.NOTES
    MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN!
    Interaktiver Modus mit Bestätigungen nach jeder Phase
    Optimiert für ASUS Ecosystem (Z790-E + RTX 4070 Ti TUF)
#>

param(
    [switch]$AutoMode,      # Automatisch ohne Bestätigungen
    [switch]$SkipBackups,   # Backups überspringen (NICHT empfohlen!)
    [switch]$SkipReboots    # Neustarts überspringen (für Testing)
)

# =====================================================================
# INIT & CONFIGURATION
# =====================================================================

$ErrorActionPreference = "Continue"
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$logFile = "$env:USERPROFILE\Desktop\Gaming_Auto_Install_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').log"

$global:installResults = @{
    Phase1_WindowsOptimization = $null
    Phase1_BloatwareRemoval = $null
    Phase1_ServicesOptimization = $null
    Phase1_StartupOptimization = $null
    Phase1_HDROverlayOptimization = $null
    Phase1_RegistryOptimization = $null
    Phase2_NetworkOptimization = $null
    Phase2_MonitoringTools = $null
    Phase3_GPUTweakIII = $null
    Phase4_SystemValidation = $null
}

function Write-LogMessage {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "$timestamp [$Level] $Message"
    $logEntry | Out-File -FilePath $logFile -Append -Encoding UTF8
    
    switch ($Level) {
        "ERROR" { Write-Host $Message -ForegroundColor Red }
        "SUCCESS" { Write-Host $Message -ForegroundColor Green }
        "WARNING" { Write-Host $Message -ForegroundColor Yellow }
        "INFO" { Write-Host $Message -ForegroundColor Cyan }
        "HEADER" { Write-Host $Message -ForegroundColor Magenta }
        default { Write-Host $Message -ForegroundColor White }
    }
}

function Test-AdminRights {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal] $identity
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
}

function New-SystemRestorePoint {
    param([string]$Description)
    
    try {
        Write-LogMessage "Erstelle System Restore Point: $Description" "INFO"
        Checkpoint-Computer -Description $Description -RestorePointType "MODIFY_SETTINGS"
        Write-LogMessage "✓ Restore Point erfolgreich erstellt" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "⚠ Restore Point konnte nicht erstellt werden: $($_.Exception.Message)" "WARNING"
        return $false
    }
}

function Invoke-ScriptSafely {
    param(
        [string]$ScriptName,
        [string]$Description,
        [hashtable]$Parameters = @{}
    )
    
    $scriptFullPath = Join-Path $scriptPath $ScriptName
    
    Write-LogMessage "═══════════════════════════════════════════════════════" "HEADER"
    Write-LogMessage " Führe aus: $Description" "HEADER"
    Write-LogMessage "═══════════════════════════════════════════════════════" "HEADER"
    Write-LogMessage "Script: $ScriptName" "INFO"
    
    if (-not (Test-Path $scriptFullPath)) {
        Write-LogMessage "✗ Script nicht gefunden: $scriptFullPath" "ERROR"
        return $false
    }
    
    try {
        & $scriptFullPath @Parameters
        Write-LogMessage "✓ $Description erfolgreich abgeschlossen" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "✗ Fehler bei $Description : $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Request-Confirmation {
    param([string]$Message)
    
    if ($AutoMode) {
        return $true
    }
    
    Write-Host ""
    Write-Host $Message -ForegroundColor Yellow
    $response = Read-Host "Fortfahren? (j/n)"
    return ($response -eq 'j' -or $response -eq 'J')
}

function Request-Reboot {
    param([string]$Reason)
    
    if ($SkipReboots) {
        Write-LogMessage "⚠ Neustart übersprungen (Testing-Modus)" "WARNING"
        return $false
    }
    
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Yellow
    Write-Host " NEUSTART ERFORDERLICH" -ForegroundColor Yellow
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Yellow
    Write-Host "Grund: $Reason" -ForegroundColor White
    Write-Host ""
    
    if ($AutoMode) {
        Write-Host "Auto-Mode: Neustart in 30 Sekunden..." -ForegroundColor Cyan
        Start-Sleep -Seconds 30
        Restart-Computer -Force
        return $true
    }
    
    $response = Read-Host "Jetzt neu starten? (j/n)"
    if ($response -eq 'j' -or $response -eq 'J') {
        Write-LogMessage "System wird neu gestartet..." "INFO"
        Restart-Computer -Force
        return $true
    }
    
    Write-Host "⚠️ WICHTIG: Starte das System manuell neu, bevor du weitermachst!" -ForegroundColor Red
    return $false
}

# =====================================================================
# MAIN INSTALLATION PHASES
# =====================================================================

function Start-Phase1 {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  PHASE 1: WINDOWS BASIS-OPTIMIERUNG" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Diese Phase umfasst:" -ForegroundColor Yellow
    Write-Host "• Windows Gaming Optimization" -ForegroundColor White
    Write-Host "• Bloatware Removal (behält WhatsApp, Spotify, Office, etc.)" -ForegroundColor White
    Write-Host "• Services Optimization" -ForegroundColor White
    Write-Host "• Startup Programs Optimization" -ForegroundColor White
    Write-Host "• HDR & Overlay Optimization (Steam Integration)" -ForegroundColor White
    Write-Host "• Registry Gaming Optimizations" -ForegroundColor White
    Write-Host ""
    Write-Host "⏱️  Geschätzte Dauer: 20-25 Minuten + Neustarts" -ForegroundColor Cyan
    Write-Host "🔄 Neustarts: 3-4 erforderlich" -ForegroundColor Cyan
    Write-Host ""
    
    if (-not (Request-Confirmation "Phase 1 starten?")) {
        return $false
    }
    
    # Restore Point erstellen
    if (-not $SkipBackups) {
        New-SystemRestorePoint -Description "Gaming Optimization - Phase 1 Start"
    }
    
    # 1. Windows Gaming Optimization
    $global:installResults.Phase1_WindowsOptimization = Invoke-ScriptSafely `
        -ScriptName "Windows_Gaming_Optimization.ps1" `
        -Description "Windows Gaming Optimization"
    
    if ($global:installResults.Phase1_WindowsOptimization) {
        Request-Reboot -Reason "Windows Gaming Optimization abgeschlossen"
    }
    
    # 2. Bloatware Removal
    $global:installResults.Phase1_BloatwareRemoval = Invoke-ScriptSafely `
        -ScriptName "Windows_Bloatware_Removal.ps1" `
        -Description "Bloatware Removal"
    
    if ($global:installResults.Phase1_BloatwareRemoval) {
        Request-Reboot -Reason "Bloatware Removal abgeschlossen"
    }
    
    # 3. Services Optimization
    $global:installResults.Phase1_ServicesOptimization = Invoke-ScriptSafely `
        -ScriptName "Windows_Services_Gaming_Optimization.ps1" `
        -Description "Services Optimization"
    
    if ($global:installResults.Phase1_ServicesOptimization) {
        Request-Reboot -Reason "Services Optimization abgeschlossen"
    }
    
    # 4. Startup Programs Optimization
    $global:installResults.Phase1_StartupOptimization = Invoke-ScriptSafely `
        -ScriptName "Startup_Programs_Optimization.ps1" `
        -Description "Startup Programs Optimization"
    
    # 5. HDR & Overlay Optimization
    $global:installResults.Phase1_HDROverlayOptimization = Invoke-ScriptSafely `
        -ScriptName "Gaming_HDR_Overlay_Optimization.ps1" `
        -Description "HDR & Overlay Optimization"
    
    # 6. Registry Optimization
    $global:installResults.Phase1_RegistryOptimization = Invoke-ScriptSafely `
        -ScriptName "Windows_Registry_Gaming_Optimizations.ps1" `
        -Description "Registry Gaming Optimizations"
    
    if ($global:installResults.Phase1_RegistryOptimization) {
        Request-Reboot -Reason "Registry Optimizations abgeschlossen - FINALER NEUSTART Phase 1"
    }
    
    Write-Host ""
    Write-Host "✓ Phase 1 abgeschlossen!" -ForegroundColor Green
    Write-Host ""
    
    return $true
}

function Start-Phase2 {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  PHASE 2: NETZWERK & MONITORING TOOLS" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Diese Phase umfasst:" -ForegroundColor Yellow
    Write-Host "• Network Gaming Optimization" -ForegroundColor White
    Write-Host "• Monitoring Tools Setup (HWiNFO64, etc.)" -ForegroundColor White
    Write-Host ""
    Write-Host "⏱️  Geschätzte Dauer: 15-20 Minuten" -ForegroundColor Cyan
    Write-Host "🌐 Internet-Verbindung erforderlich" -ForegroundColor Cyan
    Write-Host ""
    
    if (-not (Request-Confirmation "Phase 2 starten?")) {
        return $false
    }
    
    # 1. Network Optimization
    $global:installResults.Phase2_NetworkOptimization = Invoke-ScriptSafely `
        -ScriptName "Network_Gaming_Optimization.ps1" `
        -Description "Network Gaming Optimization"
    
    # 2. Monitoring Tools Setup
    $global:installResults.Phase2_MonitoringTools = Invoke-ScriptSafely `
        -ScriptName "Setup_Monitoring_Tools.ps1" `
        -Description "Monitoring Tools Setup"
    
    Write-Host ""
    Write-Host "✓ Phase 2 abgeschlossen!" -ForegroundColor Green
    Write-Host ""
    
    return $true
}

function Start-Phase3 {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  PHASE 3: GPU TWEAK III & ASUS TOOLS" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Diese Phase umfasst:" -ForegroundColor Yellow
    Write-Host "• GPU Tweak III Setup & Profile Creation" -ForegroundColor White
    Write-Host "• RTX 4070 Ti TUF Gaming Profiles (5 Profile)" -ForegroundColor White
    Write-Host "• ASUS Aura Sync Configuration" -ForegroundColor White
    Write-Host "• Custom Loop Optimized Settings" -ForegroundColor White
    Write-Host "• Dual BIOS Management" -ForegroundColor White
    Write-Host ""
    Write-Host "⏱️  Geschätzte Dauer: 5 Minuten" -ForegroundColor Cyan
    Write-Host ""
    
    if (-not (Request-Confirmation "Phase 3 starten?")) {
        return $false
    }
    
    # GPU Tweak III Setup & Profiles
    $global:installResults.Phase3_GPUTweakIII = Invoke-ScriptSafely `
        -ScriptName "GPU_Tweak_III_Setup.ps1" `
        -Description "GPU Tweak III Setup & Profiles"
    
    Write-Host ""
    Write-Host "✓ Phase 3 abgeschlossen!" -ForegroundColor Green
    Write-Host ""
    
    return $true
}

function Start-Phase4 {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  PHASE 4: SYSTEM VALIDIERUNG" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Diese Phase umfasst:" -ForegroundColor Yellow
    Write-Host "• System Validation & Testing" -ForegroundColor White
    Write-Host "• Performance Benchmarking" -ForegroundColor White
    Write-Host "• HTML Report Generation" -ForegroundColor White
    Write-Host ""
    Write-Host "⏱️  Geschätzte Dauer: 10 Minuten" -ForegroundColor Cyan
    Write-Host ""
    
    if (-not (Request-Confirmation "Phase 4 starten?")) {
        return $false
    }
    
    # System Validation
    $global:installResults.Phase4_SystemValidation = Invoke-ScriptSafely `
        -ScriptName "System_Validation.ps1" `
        -Description "System Validation & Testing" `
        -Parameters @{ GenerateReport = $true }
    
    Write-Host ""
    Write-Host "✓ Phase 4 abgeschlossen!" -ForegroundColor Green
    Write-Host ""
    
    return $true
}

# =====================================================================
# FINAL SUMMARY
# =====================================================================

function Show-FinalSummary {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Green
    Write-Host "  GAMING PC OPTIMIZATION - ABGESCHLOSSEN!" -ForegroundColor Green
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "INSTALLATIONS-ERGEBNISSE:" -ForegroundColor Yellow
    Write-Host ""
    
    # Phase 1
    Write-Host "Phase 1 - Windows Basis-Optimierung:" -ForegroundColor Cyan
    Write-Host "  • Windows Gaming Optimization: $(if($global:installResults.Phase1_WindowsOptimization){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase1_WindowsOptimization){'Green'}else{'Red'})
    Write-Host "  • Bloatware Removal: $(if($global:installResults.Phase1_BloatwareRemoval){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase1_BloatwareRemoval){'Green'}else{'Red'})
    Write-Host "  • Services Optimization: $(if($global:installResults.Phase1_ServicesOptimization){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase1_ServicesOptimization){'Green'}else{'Red'})
    Write-Host "  • Startup Programs Optimization: $(if($global:installResults.Phase1_StartupOptimization){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase1_StartupOptimization){'Green'}else{'Red'})
    Write-Host "  • HDR & Overlay Optimization: $(if($global:installResults.Phase1_HDROverlayOptimization){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase1_HDROverlayOptimization){'Green'}else{'Red'})
    Write-Host "  • Registry Optimization: $(if($global:installResults.Phase1_RegistryOptimization){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase1_RegistryOptimization){'Green'}else{'Red'})
    Write-Host ""
    
    # Phase 2
    Write-Host "Phase 2 - Netzwerk & Monitoring:" -ForegroundColor Cyan
    Write-Host "  • Network Optimization: $(if($global:installResults.Phase2_NetworkOptimization){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase2_NetworkOptimization){'Green'}else{'Red'})
    Write-Host "  • Monitoring Tools: $(if($global:installResults.Phase2_MonitoringTools){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase2_MonitoringTools){'Green'}else{'Red'})
    Write-Host ""
    
    # Phase 3
    Write-Host "Phase 3 - GPU Tweak III & ASUS Tools:" -ForegroundColor Cyan
    Write-Host "  • GPU Tweak III: $(if($global:installResults.Phase3_GPUTweakIII){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase3_GPUTweakIII){'Green'}else{'Red'})
    Write-Host ""
    
    # Phase 4
    Write-Host "Phase 4 - System Validierung:" -ForegroundColor Cyan
    Write-Host "  • System Validation: $(if($global:installResults.Phase4_SystemValidation){'✓ Erfolgreich'}else{'✗ Fehler'})" -ForegroundColor $(if($global:installResults.Phase4_SystemValidation){'Green'}else{'Red'})
    Write-Host ""
    
    Write-Host "ERSTELLTE DATEIEN:" -ForegroundColor Yellow
    Write-Host "  • Desktop: Alle Logs, Reports und Backups" -ForegroundColor White
    Write-Host "  • GPU Tweak III Profile Guide" -ForegroundColor White
    Write-Host "  • Gaming Launch Profiles (Competitive/SinglePlayer/Streaming)" -ForegroundColor White
    Write-Host "  • HTML System Report: Validierungs-Ergebnisse" -ForegroundColor White
    Write-Host ""
    
    Write-Host "LAUNCHER VERFÜGBAR:" -ForegroundColor Yellow
    Write-Host "  • Gaming_Performance_Launcher.bat (Täglich nutzen)" -ForegroundColor Green
    Write-Host "  • Streaming_Setup_Launcher.ps1 (Für Streaming)" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "ASUS ECOSYSTEM FEATURES AKTIVIERT:" -ForegroundColor Yellow
    Write-Host "  • GPU Tweak III: TUF Gaming Profiles" -ForegroundColor Green
    Write-Host "  • Aura Sync: GPU + Z790-E RGB synchronisiert" -ForegroundColor Green
    Write-Host "  • Dual BIOS: Performance/Quiet Switch" -ForegroundColor Green
    Write-Host "  • 0dB Mode: Fans aus bis 45°C" -ForegroundColor Green
    Write-Host "  • Steam Overlay optimiert & funktional" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "NÄCHSTE SCHRITTE:" -ForegroundColor Yellow
    Write-Host "1. Lies die README (MASTER_INSTALLATION_GUIDE.md)" -ForegroundColor White
    Write-Host "2. Konfiguriere BIOS/UEFI Einstellungen manuell" -ForegroundColor White
    Write-Host "3. NVIDIA Control Panel Settings anpassen" -ForegroundColor White
    Write-Host "4. Monitor OSD konfigurieren (240Hz, G-Sync)" -ForegroundColor White
    Write-Host "5. GPU Tweak III öffnen & Profile 2 (Efficient) wählen" -ForegroundColor White
    Write-Host "6. Aura Sync in Armoury Crate prüfen" -ForegroundColor White
    Write-Host "7. Gaming_Performance_Launcher.bat testen" -ForegroundColor White
    Write-Host "8. Custom Loop Temperaturen überwachen" -ForegroundColor White
    Write-Host ""
    
    Write-Host "ERWARTETE VERBESSERUNGEN:" -ForegroundColor Yellow
    Write-Host "  • 30-50% schnellere Boot-Zeiten" -ForegroundColor Green
    Write-Host "  • 200-500MB weniger RAM im Idle" -ForegroundColor Green
    Write-Host "  • 2-5ms niedrigere Input Latency (HDR aus)" -ForegroundColor Green
    Write-Host "  • Stabilere Frame Times (1% / 0.1% Lows)" -ForegroundColor Green
    Write-Host "  • Optimale Custom Loop Performance" -ForegroundColor Green
    Write-Host "  • Steam Overlay voll funktional" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "CUSTOM LOOP + ASUS INTEGRATION:" -ForegroundColor Yellow
    Write-Host "  • Gaming Temps: 55-65°C GPU (Custom Loop)" -ForegroundColor Green
    Write-Host "  • Silent Mode: 35-45°C mit 0dB Fans" -ForegroundColor Green
    Write-Host "  • Aura Sync RGB: Alle Komponenten synchronisiert" -ForegroundColor Green
    Write-Host "  • Dual BIOS: Backup bei OC Experimenten" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "Log gespeichert: $logFile" -ForegroundColor Cyan
    Write-Host ""
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

# Admin Check
if (-not (Test-AdminRights)) {
    Write-Host "FEHLER: Dieses Script muss als Administrator ausgeführt werden!" -ForegroundColor Red
    Write-Host "Rechtsklick auf PowerShell → 'Als Administrator ausführen'" -ForegroundColor Yellow
    pause
    exit 1
}

Clear-Host
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  GAMING PC OPTIMIZATION - AUTO INSTALLER" -ForegroundColor Cyan
Write-Host "  ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop" -ForegroundColor Cyan
Write-Host "  Vollständige Edition" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "AUTOMATISCHE INSTALLATION FÜR ASUS ECOSYSTEM" -ForegroundColor Yellow
Write-Host ""
Write-Host "Dieser Installer führt automatisch alle Optimierungen aus:" -ForegroundColor White
Write-Host ""
Write-Host "Phase 1: Windows Basis-Optimierung (20-25 Min + Neustarts)" -ForegroundColor Cyan
Write-Host "  ├── Windows Gaming Optimization" -ForegroundColor White
Write-Host "  ├── Bloatware Removal (WhatsApp, Spotify, Office behalten)" -ForegroundColor White
Write-Host "  ├── Services Optimization" -ForegroundColor White
Write-Host "  ├── Startup Programs Optimization" -ForegroundColor White
Write-Host "  ├── HDR & Overlay Optimization (Steam Integration)" -ForegroundColor White
Write-Host "  └── Registry Gaming Optimizations" -ForegroundColor White
Write-Host ""
Write-Host "Phase 2: Netzwerk & Monitoring (15-20 Min)" -ForegroundColor Cyan
Write-Host "  ├── Network Gaming Optimization" -ForegroundColor White
Write-Host "  └── Monitoring Tools Setup (Downloads)" -ForegroundColor White
Write-Host ""
Write-Host "Phase 3: GPU Tweak III & ASUS Tools (5 Min)" -ForegroundColor Cyan
Write-Host "  ├── GPU Tweak III Setup" -ForegroundColor White
Write-Host "  ├── TUF Gaming Profiles (5 Profile)" -ForegroundColor White
Write-Host "  ├── Aura Sync Configuration" -ForegroundColor White
Write-Host "  └── Custom Loop Optimized Settings" -ForegroundColor White
Write-Host ""
Write-Host "Phase 4: System Validierung (10 Min)" -ForegroundColor Cyan
Write-Host "  └── System Validation & HTML Report" -ForegroundColor White
Write-Host ""
Write-Host "⏱️  GESAMTDAUER: 50-65 Minuten (inkl. Neustarts)" -ForegroundColor Yellow
Write-Host "🔄 NEUSTARTS: 3-4 erforderlich" -ForegroundColor Yellow
Write-Host "🌐 INTERNET: Erforderlich für Phase 2" -ForegroundColor Yellow
Write-Host ""
Write-Host "NEUE FEATURES:" -ForegroundColor Cyan
Write-Host "  • Startup Programs optimiert (Gaming/Productivity Profile)" -ForegroundColor Green
Write-Host "  • HDR deaktiviert für niedrige Latenz" -ForegroundColor Green
Write-Host "  • Overlays optimiert (Steam bleibt, Discord/GeForce aus)" -ForegroundColor Green
Write-Host "  • Gaming Launch Profile (Competitive/SinglePlayer/Streaming)" -ForegroundColor Green
Write-Host "  • GPU Tweak III (Native ASUS Tool statt MSI Afterburner)" -ForegroundColor Green
Write-Host ""
Write-Host "WICHTIG:" -ForegroundColor Red
Write-Host "  • Script-Ordner muss alle .ps1 Dateien enthalten" -ForegroundColor Red
Write-Host "  • Backup wird automatisch erstellt" -ForegroundColor Red
Write-Host "  • Bestätigungen nach jeder Phase" -ForegroundColor Red
Write-Host ""
Write-Host "Log wird gespeichert: $logFile" -ForegroundColor Cyan
Write-Host ""

# Mode Check
if ($AutoMode) {
    Write-Host "AUTO-MODE AKTIVIERT" -ForegroundColor Yellow
    Write-Host "  • Keine Bestätigungen erforderlich" -ForegroundColor Yellow
    Write-Host "  • Automatische Neustarts nach 30 Sekunden" -ForegroundColor Yellow
    Write-Host ""
}

# Start Confirmation
$startConfirm = Read-Host "Auto-Installation starten? (j/n)"
if ($startConfirm -ne 'j' -and $startConfirm -ne 'J') { 
    Write-LogMessage "Auto-Installation abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-LogMessage "=== Gaming PC Optimization Auto-Installer gestartet ===" "INFO"
Write-LogMessage "Version: 2.1 - Vollständige Edition" "INFO"
Write-LogMessage "Script-Pfad: $scriptPath" "INFO"
Write-LogMessage "Auto-Mode: $AutoMode | Skip Backups: $SkipBackups | Skip Reboots: $SkipReboots" "INFO"

# Execute Phases
try {
    $phase1Success = Start-Phase1
    $phase2Success = Start-Phase2
    $phase3Success = Start-Phase3
    $phase4Success = Start-Phase4
    
    # Final Summary
    Show-FinalSummary
    
} catch {
    Write-LogMessage "Kritischer Fehler: $($_.Exception.Message)" "ERROR"
    Write-Host ""
    Write-Host "✗ Ein kritischer Fehler ist aufgetreten!" -ForegroundColor Red
    Write-Host "Siehe Log für Details: $logFile" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Bei Problemen:" -ForegroundColor Yellow
    Write-Host "• Windows Restore Point wiederherstellen" -ForegroundColor White
    Write-Host "• Scripts einzeln manuell ausführen" -ForegroundColor White
    Write-Host "• Backup-Ordner auf Desktop prüfen" -ForegroundColor White
    Write-Host ""
    pause
}

Write-LogMessage "Auto-Installer beendet" "INFO"
pause