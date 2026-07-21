# =====================================================================
# LAPTOP SPEED OPTIMIZATION SCRIPT
# Für langsame Windows-Laptops: Analyse + Bereinigung + Beschleunigung
# Version: 1.0 - Juli 2026
# =====================================================================

<#
.SYNOPSIS
    Macht langsame Windows-Laptops wieder schnell - sicher und umkehrbar.

.DESCRIPTION
    Dieses Skript ist speziell für LAPTOPS gedacht (nicht für den Desktop-PC!):
    - Phase 1: ANALYSE - findet heraus, WARUM der Laptop langsam ist
      (HDD statt SSD, volle Festplatte, zu viele Autostarts, zu wenig RAM,
       falscher Energieplan, lange kein echter Neustart, ...)
    - Phase 2: BEREINIGUNG - Temp-Dateien, Update-Cache, Thumbnail-Cache
    - Phase 3: AUTOSTART - deaktiviert bekannte Bremsen (Spotify, Discord,
      Steam, Updater, ...) - umkehrbar über den Task-Manager
    - Phase 4: WINDOWS-EINSTELLUNGEN - visuelle Effekte, Transparenz,
      Web-Suche im Startmenü, Vorschläge/Werbung, Game DVR
    - Phase 5: ENERGIEPLAN - laptop-sicher (KEIN Ultimate Performance,
      KEINE Thermal-Tweaks - der Laptop braucht seinen Hitzeschutz!)
    - Phase 6: DIENSTE - nur minimale, sichere Anpassungen
      (SysMain wird nur bei erkannter HDD deaktiviert)
    - Phase 7: BLOATWARE - entfernt vorinstallierte Junk-Apps
      (behält WhatsApp, Spotify, Office, Store, Fotos, Rechner, Phone Link)

.PARAMETER AnalyseOnly
    Führt NUR die Analyse durch, ändert nichts am System.

.PARAMETER SkipBackup
    Überspringt Wiederherstellungspunkt und Backups (nicht empfohlen).

.PARAMETER QuietMode
    Keine Rückfragen, keine Konsolen-Ausgabe (für Automatisierung).

.PARAMETER DeepClean
    Zusätzlich: Windows-Komponentenbereinigung (DISM) und Papierkorb.
    Dauert deutlich länger (10-30 Minuten).

.NOTES
    MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN!
    (Am einfachsten über Laptop_Optimierung_Start.bat)
    Erstellt automatisch Wiederherstellungspunkt + Registry-Backups.
    Sicherheitsfunktionen (Defender, Firewall, UAC) werden NICHT angefasst.
#>

param(
    [switch]$AnalyseOnly,
    [switch]$SkipBackup,
    [switch]$QuietMode,
    [switch]$DeepClean
)

# =====================================================================
# INIT & ADMIN CHECK
# =====================================================================

$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"
$logFile = "$env:USERPROFILE\Desktop\Laptop_Optimierung_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').log"
$reportFile = "$env:USERPROFILE\Desktop\Laptop_Optimierung_Bericht_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').txt"

function Write-LogMessage {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp [$Level] $Message" | Out-File -FilePath $logFile -Append -Encoding UTF8

    if (-not $QuietMode) {
        switch ($Level) {
            "ERROR"   { Write-Host $Message -ForegroundColor Red }
            "SUCCESS" { Write-Host $Message -ForegroundColor Green }
            "WARNING" { Write-Host $Message -ForegroundColor Yellow }
            "INFO"    { Write-Host $Message -ForegroundColor Cyan }
            default   { Write-Host $Message -ForegroundColor White }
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
    Write-Host "Einfachster Weg: Doppelklick auf 'Laptop_Optimierung_Start.bat'" -ForegroundColor Yellow
    Write-Host "Oder: Rechtsklick auf PowerShell → 'Als Administrator ausführen'" -ForegroundColor Yellow
    pause
    exit 1
}

# =====================================================================
# BEFUND-SAMMLUNG (Warum ist der Laptop langsam?)
# =====================================================================

$script:Befunde = New-Object System.Collections.Generic.List[object]

function Add-Befund {
    param(
        [ValidateSet("KRITISCH", "HOCH", "MITTEL", "INFO")]
        [string]$Schwere,
        [string]$Titel,
        [string]$Empfehlung
    )
    $script:Befunde.Add([PSCustomObject]@{
        Schwere    = $Schwere
        Titel      = $Titel
        Empfehlung = $Empfehlung
    })
}

# =====================================================================
# PHASE 1: SYSTEM-ANALYSE
# =====================================================================

function Get-SystemAnalyse {
    Write-LogMessage "=== PHASE 1: SYSTEM-ANALYSE ===" "INFO"
    $info = [ordered]@{}

    # --- Betriebssystem ---
    $os = Get-CimInstance Win32_OperatingSystem
    $info.OSName = $os.Caption
    $info.OSBuild = $os.BuildNumber
    Write-LogMessage "System: $($info.OSName) (Build $($info.OSBuild))" "INFO"

    if ($info.OSName -match "Windows 10") {
        Add-Befund "HOCH" "Windows 10 erhält seit Oktober 2025 keine regulären Sicherheitsupdates mehr" `
            "Upgrade auf Windows 11 prüfen (Einstellungen → Windows Update) oder ESU-Programm nutzen"
    }

    # --- Uptime (Fast Startup versteckt fehlende Neustarts!) ---
    $uptime = (Get-Date) - $os.LastBootUpTime
    $info.UptimeTage = [math]::Round($uptime.TotalDays, 1)
    Write-LogMessage "Letzter echter Systemstart vor: $($info.UptimeTage) Tagen" "INFO"
    if ($uptime.TotalDays -gt 7) {
        Add-Befund "HOCH" "Kein echter Neustart seit $($info.UptimeTage) Tagen ('Herunterfahren' zählt wegen Schnellstart NICHT!)" `
            "Start → Ein/Aus → 'Neu starten' ausführen - das leert Speicher und wendet Updates an"
    }

    # --- CPU ---
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $info.CPU = $cpu.Name.Trim()
    $info.CPUKerne = $cpu.NumberOfLogicalProcessors
    Write-LogMessage "CPU: $($info.CPU) ($($info.CPUKerne) Threads)" "INFO"

    # --- RAM ---
    $ramGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
    $ramFreiGB = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
    $ramAuslastung = [math]::Round((($ramGB - $ramFreiGB) / $ramGB) * 100)
    $info.RAMGesamtGB = $ramGB
    $info.RAMAuslastungProzent = $ramAuslastung
    Write-LogMessage "RAM: $ramGB GB gesamt, aktuell $ramAuslastung% belegt" "INFO"

    if ($ramGB -lt 7.5) {
        Add-Befund "KRITISCH" "Nur $ramGB GB RAM - das ist für Windows 10/11 heute zu wenig, alles lagert auf die Festplatte aus" `
            "RAM-Aufrüstung auf mindestens 16 GB prüfen (oft 30-60 EUR und der zweitgrößte Speed-Gewinn)"
    } elseif ($ramAuslastung -ge 85) {
        Add-Befund "HOCH" "RAM zu $ramAuslastung% voll - Windows muss ständig auslagern" `
            "Autostart-Programme reduzieren (macht dieses Skript), Browser-Tabs schließen, RAM-Fresser unten prüfen"
    }

    # --- Top RAM-Verbraucher ---
    $topProzesse = Get-Process | Group-Object ProcessName | ForEach-Object {
        [PSCustomObject]@{
            Name   = $_.Name
            RAM_MB = [math]::Round(($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB)
            Anzahl = $_.Count
        }
    } | Sort-Object RAM_MB -Descending | Select-Object -First 5
    $info.TopProzesse = $topProzesse
    Write-LogMessage "Größte RAM-Verbraucher:" "INFO"
    foreach ($p in $topProzesse) {
        Write-LogMessage ("  • {0} ({1}x): {2} MB" -f $p.Name, $p.Anzahl, $p.RAM_MB) "INFO"
    }

    # --- Systemlaufwerk: SSD oder HDD? ---
    $info.IstHDD = $false
    $info.LaufwerkTyp = "Unbekannt"
    try {
        $part = Get-Partition -DriveLetter C -ErrorAction Stop
        $physDisk = Get-PhysicalDisk | Where-Object { $_.DeviceId -eq $part.DiskNumber } | Select-Object -First 1
        if ($physDisk) {
            $info.LaufwerkTyp = "$($physDisk.MediaType)"
            $info.LaufwerkModell = $physDisk.FriendlyName
            $info.LaufwerkZustand = "$($physDisk.HealthStatus)"
            Write-LogMessage "Systemlaufwerk: $($physDisk.FriendlyName) [$($info.LaufwerkTyp)] - Zustand: $($info.LaufwerkZustand)" "INFO"

            if ("$($physDisk.MediaType)" -eq "HDD") {
                $info.IstHDD = $true
                Add-Befund "KRITISCH" "Windows läuft auf einer klassischen HDD-Festplatte - DIE Hauptursache für 'alles lädt ewig'" `
                    "SSD-Upgrade einbauen (ab ca. 30-50 EUR): Bootzeit und Ladezeiten werden 5-10x schneller. Kein Software-Tweak ersetzt das!"
            }
            if ("$($physDisk.HealthStatus)" -ne "Healthy" -and $physDisk.HealthStatus) {
                Add-Befund "KRITISCH" "Festplatten-Zustand: $($physDisk.HealthStatus) - möglicher Defekt!" `
                    "SOFORT wichtige Daten sichern und Festplatte tauschen. Ein sterbendes Laufwerk macht das System extrem langsam."
            }
        }
    } catch {
        Write-LogMessage "Laufwerkstyp konnte nicht ermittelt werden: $($_.Exception.Message)" "WARNING"
    }

    # --- Freier Speicherplatz auf C: ---
    $driveC = Get-PSDrive C
    $freiGB = [math]::Round($driveC.Free / 1GB, 1)
    $gesamtGB = [math]::Round(($driveC.Free + $driveC.Used) / 1GB, 1)
    $freiProzent = [math]::Round(($driveC.Free / ($driveC.Free + $driveC.Used)) * 100)
    $info.FreiGB = $freiGB
    $info.FreiProzent = $freiProzent
    Write-LogMessage "Laufwerk C: $freiGB GB von $gesamtGB GB frei ($freiProzent%)" "INFO"

    if ($freiGB -lt 20 -or $freiProzent -lt 10) {
        Add-Befund "KRITISCH" "Laufwerk C: fast voll ($freiGB GB frei) - Windows braucht Platz zum Auslagern und für Updates" `
            "Bereinigung ausführen (macht dieses Skript), große Dateien/Spiele auslagern, ungenutzte Programme deinstallieren"
    } elseif ($freiGB -lt 40) {
        Add-Befund "MITTEL" "Wenig freier Speicherplatz auf C: ($freiGB GB)" `
            "Bereinigung ausführen und ungenutzte Programme deinstallieren"
    }

    # --- Akku vorhanden? (Laptop-Check) ---
    $batterie = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
    $info.IstLaptop = [bool]$batterie
    if (-not $info.IstLaptop) {
        Write-LogMessage "Hinweis: Kein Akku erkannt - für Desktop-PCs die anderen Skripte im Paket nutzen!" "WARNING"
    }

    # --- Energieplan ---
    $aktiverPlan = powercfg -getactivescheme
    $info.Energieplan = ($aktiverPlan -replace '^.*\((.*)\).*$', '$1')
    Write-LogMessage "Aktiver Energieplan: $($info.Energieplan)" "INFO"
    if ($aktiverPlan -match "a1841308-3541-4fab-bc81-f71556f20b4a") {
        Add-Befund "HOCH" "Energiesparmodus ist aktiv - drosselt CPU massiv" `
            "Auf 'Ausbalanciert' wechseln (macht dieses Skript)"
    }

    # --- Autostart-Programme zählen ---
    $autostartAnzahl = 0
    $runKeys = @(
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
    )
    foreach ($key in $runKeys) {
        if (Test-Path $key) {
            $autostartAnzahl += ((Get-Item $key).Property | Where-Object { $_ -ne "(default)" }).Count
        }
    }
    $startupOrdner = @(
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup",
        "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"
    )
    foreach ($ordner in $startupOrdner) {
        if (Test-Path $ordner) {
            $autostartAnzahl += (Get-ChildItem $ordner -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -ne "desktop.ini" }).Count
        }
    }
    $info.AutostartAnzahl = $autostartAnzahl
    Write-LogMessage "Autostart-Einträge gefunden: $autostartAnzahl" "INFO"
    if ($autostartAnzahl -ge 10) {
        Add-Befund "HOCH" "$autostartAnzahl Autostart-Programme bremsen jeden Systemstart" `
            "Bekannte Bremsen deaktivieren (macht dieses Skript), Rest im Task-Manager → Autostart prüfen"
    } elseif ($autostartAnzahl -ge 6) {
        Add-Befund "MITTEL" "$autostartAnzahl Autostart-Programme verlangsamen den Systemstart" `
            "Task-Manager → Autostart: alles deaktivieren, was nicht sofort gebraucht wird"
    }

    # --- Ausstehender Neustart (halb installierte Updates)? ---
    $rebootAusstehend = (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending") -or
                        (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired")
    $info.NeustartAusstehend = $rebootAusstehend
    if ($rebootAusstehend) {
        Add-Befund "HOCH" "Windows wartet auf einen Neustart (halb installierte Updates bremsen im Hintergrund)" `
            "System neu starten, damit Updates fertig installiert werden"
    }

    # --- Windows Defender Status ---
    try {
        $defender = Get-MpComputerStatus -ErrorAction Stop
        if ($defender.AntivirusEnabled) {
            $letzterScan = $defender.QuickScanEndTime
            if (-not $letzterScan -or ((Get-Date) - $letzterScan).TotalDays -gt 14) {
                Add-Befund "MITTEL" "Letzter Viren-Schnellscan liegt lange zurück - Malware/Adware ist eine häufige Bremse" `
                    "Windows-Sicherheit öffnen → Viren- & Bedrohungsschutz → 'Vollständige Überprüfung' laufen lassen"
            }
        }
    } catch {
        Write-LogMessage "Defender-Status nicht abrufbar (anderes Antivirus-Programm installiert?)" "WARNING"
        Add-Befund "INFO" "Windows Defender antwortet nicht - läuft ein zusätzliches Antivirus-Programm (McAfee/Norton-Testversion)?" `
            "Doppelte Virenscanner bremsen massiv: vorinstallierte AV-Testversionen deinstallieren, Defender reicht"
    }

    Write-LogMessage "Analyse abgeschlossen: $($script:Befunde.Count) Befunde" "SUCCESS"
    return [PSCustomObject]$info
}

function Show-Befunde {
    if (-not $QuietMode) {
        Write-Host ""
        Write-Host "================================================================" -ForegroundColor Cyan
        Write-Host "   DIAGNOSE: WARUM IST DER LAPTOP LANGSAM?" -ForegroundColor Green
        Write-Host "================================================================" -ForegroundColor Cyan
        if ($script:Befunde.Count -eq 0) {
            Write-Host "Keine offensichtlichen Bremsen gefunden - Bereinigung lohnt sich trotzdem." -ForegroundColor Green
        }
        $sortierung = @{ "KRITISCH" = 0; "HOCH" = 1; "MITTEL" = 2; "INFO" = 3 }
        foreach ($b in ($script:Befunde | Sort-Object { $sortierung[$_.Schwere] })) {
            $farbe = switch ($b.Schwere) {
                "KRITISCH" { "Red" }
                "HOCH"     { "Yellow" }
                "MITTEL"   { "Cyan" }
                default    { "Gray" }
            }
            Write-Host ""
            Write-Host "[$($b.Schwere)] $($b.Titel)" -ForegroundColor $farbe
            Write-Host "   → $($b.Empfehlung)" -ForegroundColor White
        }
        Write-Host ""
    }
}

# =====================================================================
# BACKUP
# =====================================================================

function New-SystemBackup {
    if ($SkipBackup) {
        Write-LogMessage "Backup übersprungen (Parameter -SkipBackup)" "WARNING"
        return $null
    }
    try {
        $backupPath = "$env:USERPROFILE\Desktop\Laptop_Optimierung_Backup_$(Get-Date -Format 'yyyy-MM-dd_HH-mm')"
        New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
        Write-LogMessage "Erstelle System-Backup..." "INFO"

        try {
            Checkpoint-Computer -Description "Laptop Speed Optimization" -RestorePointType "MODIFY_SETTINGS"
            Write-LogMessage "✓ Windows Wiederherstellungspunkt erstellt" "SUCCESS"
        } catch {
            Write-LogMessage "⚠ Wiederherstellungspunkt nicht möglich (evtl. Systemschutz deaktiviert oder erst kürzlich einer erstellt)" "WARNING"
        }

        # Autostart-Registry sichern
        reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" "$backupPath\Autostart_HKCU_Run.reg" /y >$null 2>&1
        reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" "$backupPath\Autostart_HKLM_Run.reg" /y >$null 2>&1
        reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved" "$backupPath\StartupApproved_HKCU.reg" /y >$null 2>&1
        reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved" "$backupPath\StartupApproved_HKLM.reg" /y >$null 2>&1

        # Visuelle Effekte / Explorer-Einstellungen sichern
        reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "$backupPath\VisualEffects.reg" /y >$null 2>&1
        reg export "HKCU\Control Panel\Desktop" "$backupPath\ControlPanel_Desktop.reg" /y >$null 2>&1

        # Dienste-Zustand sichern (für manuelles Zurücksetzen)
        Get-Service | Select-Object Name, DisplayName, StartType, Status |
            Export-Csv "$backupPath\Dienste_Zustand.csv" -NoTypeInformation -Encoding UTF8

        # Energiepläne sichern
        powercfg -list | Out-File "$backupPath\Energieplaene.txt" -Encoding UTF8

        Write-LogMessage "✓ Backup erstellt: $backupPath" "SUCCESS"
        return $backupPath
    } catch {
        Write-LogMessage "Fehler beim Backup: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# PHASE 2: BEREINIGUNG
# =====================================================================

function Clear-TempDateien {
    Write-LogMessage "=== PHASE 2: BEREINIGUNG ===" "INFO"
    Write-LogMessage "Lösche temporäre Dateien..." "INFO"
    try {
        $tempPfade = @($env:TEMP, "$env:windir\Temp")
        foreach ($pfad in $tempPfade) {
            if (Test-Path $pfad) {
                Get-ChildItem $pfad -Force -ErrorAction SilentlyContinue |
                    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
        Write-LogMessage "✓ Temp-Ordner geleert (gesperrte Dateien wurden übersprungen)" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Temp-Bereinigung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Clear-UpdateCache {
    Write-LogMessage "Leere Windows-Update-Download-Cache..." "INFO"
    try {
        Stop-Service wuauserv, bits -Force -ErrorAction SilentlyContinue
        $downloadPfad = "$env:windir\SoftwareDistribution\Download"
        if (Test-Path $downloadPfad) {
            Get-ChildItem $downloadPfad -Force -ErrorAction SilentlyContinue |
                Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
        }
        Start-Service bits, wuauserv -ErrorAction SilentlyContinue

        # Übermittlungsoptimierungs-Cache (Delivery Optimization)
        try {
            Delete-DeliveryOptimizationCache -Force -ErrorAction Stop
            Write-LogMessage "✓ Übermittlungsoptimierungs-Cache geleert" "SUCCESS"
        } catch {
            Write-LogMessage "Übermittlungsoptimierungs-Cache übersprungen" "WARNING"
        }

        Write-LogMessage "✓ Update-Cache geleert" "SUCCESS"
        return $true
    } catch {
        Start-Service bits, wuauserv -ErrorAction SilentlyContinue
        Write-LogMessage "Fehler bei Update-Cache: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Clear-ThumbnailCache {
    Write-LogMessage "Leere Miniaturansichten-Cache..." "INFO"
    try {
        Get-ChildItem "$env:LOCALAPPDATA\Microsoft\Windows\Explorer" -Filter "thumbcache_*.db" -Force -ErrorAction SilentlyContinue |
            Remove-Item -Force -ErrorAction SilentlyContinue
        Write-LogMessage "✓ Thumbnail-Cache geleert (wird automatisch neu aufgebaut)" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Thumbnail-Cache übersprungen: $($_.Exception.Message)" "WARNING"
        return $false
    }
}

function Invoke-TiefenBereinigung {
    if (-not $DeepClean) {
        Write-LogMessage "Tiefenbereinigung übersprungen (nur mit Parameter -DeepClean)" "INFO"
        return $true
    }
    try {
        Write-LogMessage "Leere Papierkorb..." "INFO"
        Clear-RecycleBin -Force -ErrorAction SilentlyContinue
        Write-LogMessage "✓ Papierkorb geleert" "SUCCESS"

        Write-LogMessage "Starte Windows-Komponentenbereinigung (DISM) - das kann 10-30 Minuten dauern..." "INFO"
        Start-Process -FilePath "dism.exe" -ArgumentList "/Online", "/Cleanup-Image", "/StartComponentCleanup" -Wait -NoNewWindow
        Write-LogMessage "✓ Komponentenbereinigung abgeschlossen" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Tiefenbereinigung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Enable-StorageSense {
    Write-LogMessage "Aktiviere automatische Speicheroptimierung (Storage Sense)..." "INFO"
    try {
        $ssPfad = "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy"
        if (-not (Test-Path $ssPfad)) { New-Item -Path $ssPfad -Force | Out-Null }
        Set-ItemProperty -Path $ssPfad -Name "01" -Value 1 -Type DWord -Force
        Write-LogMessage "✓ Storage Sense aktiviert (räumt künftig automatisch auf)" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Storage Sense konnte nicht aktiviert werden: $($_.Exception.Message)" "WARNING"
        return $false
    }
}

# =====================================================================
# PHASE 3: AUTOSTART ENTSCHLACKEN
# =====================================================================

function Optimize-Autostart {
    Write-LogMessage "=== PHASE 3: AUTOSTART ENTSCHLACKEN ===" "INFO"

    # Bekannte Bremsen, die NICHT sofort beim Start gebraucht werden.
    # Deaktivierung wie im Task-Manager - jederzeit dort wieder aktivierbar!
    # Bewusst NICHT in der Liste: OneDrive (Sync!), Antivirus, Audio-/Grafik-Treiber-Tools
    $bremsenMuster = @(
        "Spotify", "Discord", "Steam", "EpicGamesLauncher", "GalaxyClient",
        "Battle\.net", "RiotClient", "EADesktop", "Origin", "Ubisoft", "Uplay",
        "Skype", "Zoom", "iTunesHelper", "QuickTime", "CCXProcess",
        "Adobe.*Updater", "AdobeAAMUpdater", "AdobeGCInvoker", "Acrobat Assistant",
        "SunJavaUpdateSched", "CyberLink", "WildTangent", "Overwolf",
        "MicrosoftEdgeAutoLaunch", "com\.squirrel\.Teams\.Teams"
    ) -join "|"

    $deaktiviert = New-Object System.Collections.Generic.List[string]
    $verbleibend = New-Object System.Collections.Generic.List[string]

    # Run-Keys und die zugehörigen StartupApproved-Pfade (Task-Manager-Methode)
    $ziele = @(
        @{ Run = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
           Approved = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run" },
        @{ Run = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
           Approved = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run" },
        @{ Run = "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
           Approved = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32" }
    )

    # Binärwert im Task-Manager-Format: erstes Byte 03 = deaktiviert
    $deaktiviertWert = [byte[]](3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)

    foreach ($ziel in $ziele) {
        if (-not (Test-Path $ziel.Run)) { continue }
        $eintraege = (Get-Item $ziel.Run).Property | Where-Object { $_ -and $_ -ne "(default)" }

        foreach ($name in $eintraege) {
            $befehl = (Get-ItemProperty -Path $ziel.Run -Name $name -ErrorAction SilentlyContinue).$name

            # Bereits im Task-Manager deaktiviert? Dann überspringen.
            $schonDeaktiviert = $false
            if (Test-Path $ziel.Approved) {
                $vorhanden = (Get-ItemProperty -Path $ziel.Approved -Name $name -ErrorAction SilentlyContinue).$name
                if ($vorhanden -and ($vorhanden[0] % 2 -eq 1)) { $schonDeaktiviert = $true }
            }
            if ($schonDeaktiviert) { continue }

            if (($name -match $bremsenMuster) -or ($befehl -match $bremsenMuster)) {
                try {
                    if (-not (Test-Path $ziel.Approved)) { New-Item -Path $ziel.Approved -Force | Out-Null }
                    Set-ItemProperty -Path $ziel.Approved -Name $name -Value $deaktiviertWert -Type Binary -Force
                    $deaktiviert.Add($name)
                    Write-LogMessage "✓ Autostart deaktiviert: $name" "SUCCESS"
                } catch {
                    Write-LogMessage "⚠ Konnte $name nicht deaktivieren: $($_.Exception.Message)" "WARNING"
                }
            } else {
                $verbleibend.Add($name)
            }
        }
    }

    if ($deaktiviert.Count -eq 0) {
        Write-LogMessage "Keine bekannten Autostart-Bremsen gefunden" "INFO"
    } else {
        Write-LogMessage "✓ $($deaktiviert.Count) Autostart-Bremsen deaktiviert (Task-Manager → Autostart zum Wiederaktivieren)" "SUCCESS"
    }
    if ($verbleibend.Count -gt 0) {
        Write-LogMessage "Verbleibende aktive Autostarts (bitte selbst im Task-Manager prüfen): $($verbleibend -join ', ')" "INFO"
    }

    $script:AutostartDeaktiviert = $deaktiviert
    return $true
}

# =====================================================================
# PHASE 4: WINDOWS-EINSTELLUNGEN
# =====================================================================

function Optimize-VisuelleEffekte {
    Write-LogMessage "=== PHASE 4: WINDOWS-EINSTELLUNGEN ===" "INFO"
    Write-LogMessage "Reduziere visuelle Effekte (Schrift bleibt geglättet, Vorschaubilder bleiben an)..." "INFO"
    try {
        # Benutzerdefinierte Einstellungen statt "Beste Leistung" -
        # so bleiben Schriftglättung und Miniaturansichten erhalten
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name "VisualFXSetting" -Value 3 -Type DWord -Force

        # Performance-Maske: Animationen aus, Schriftglättung an
        Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "UserPreferencesMask" -Value ([byte[]](0x90, 0x12, 0x03, 0x80, 0x10, 0x00, 0x00, 0x00)) -Type Binary -Force

        # Fenster-Animationen aus
        Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value "0" -Type String -Force
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAnimations" -Value 0 -Type DWord -Force

        # Menüs schneller öffnen (Standard: 400ms)
        Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value "100" -Type String -Force

        # Schriftglättung sicherstellen
        Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothing" -Value "2" -Type String -Force

        # Transparenz-Effekte aus (spürbar auf schwachen iGPUs)
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0 -Type DWord -Force

        Write-LogMessage "✓ Visuelle Effekte reduziert (Abmelden/Neustart macht alles sichtbar)" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei visuellen Effekten: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Optimize-WindowsEinstellungen {
    Write-LogMessage "Deaktiviere Werbung, Vorschläge und Hintergrund-Ballast..." "INFO"
    try {
        # Windows-Vorschläge, App-Werbung, automatische App-Installationen
        $cdm = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
        if (-not (Test-Path $cdm)) { New-Item -Path $cdm -Force | Out-Null }
        Set-ItemProperty -Path $cdm -Name "SilentInstalledAppsEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path $cdm -Name "SystemPaneSuggestionsEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path $cdm -Name "SoftLandingEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path $cdm -Name "SubscribedContent-338388Enabled" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path $cdm -Name "SubscribedContent-338389Enabled" -Value 0 -Type DWord -Force

        # Web-Suche im Startmenü aus (Startmenü-Suche wird schneller)
        $suche = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"
        if (-not (Test-Path $suche)) { New-Item -Path $suche -Force | Out-Null }
        Set-ItemProperty -Path $suche -Name "BingSearchEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path $suche -Name "CortanaConsent" -Value 0 -Type DWord -Force

        # Widgets-Symbol in der Taskleiste aus (Windows 11, spart RAM)
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

        # Game DVR / Hintergrundaufnahme aus (bremst auch Nicht-Gamer)
        $gameDvr = "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR"
        if (-not (Test-Path $gameDvr)) { New-Item -Path $gameDvr -Force | Out-Null }
        Set-ItemProperty -Path $gameDvr -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

        Write-LogMessage "✓ Vorschläge/Werbung/Game DVR deaktiviert" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Windows-Einstellungen: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# PHASE 5: ENERGIEPLAN (LAPTOP-SICHER!)
# =====================================================================

function Optimize-Energieplan {
    Write-LogMessage "=== PHASE 5: ENERGIEPLAN (laptop-sicher) ===" "INFO"
    try {
        $aktiverPlan = powercfg -getactivescheme

        # Energiesparmodus aktiv? → auf Ausbalanciert wechseln.
        # Bewusst KEIN "Höchstleistung"/"Ultimate" auf dem Laptop:
        # mehr Hitze + leerer Akku, kaum Alltagsgewinn. Der Hitzeschutz bleibt unangetastet!
        if ($aktiverPlan -match "a1841308-3541-4fab-bc81-f71556f20b4a") {
            powercfg -setactive 381b4222-f694-41f0-9685-ff5bb260df2e
            Write-LogMessage "✓ Energiesparmodus war aktiv → auf 'Ausbalanciert' umgestellt" "SUCCESS"
        } else {
            $planName = $aktiverPlan -replace '^.*\((.*)\).*$', '$1'
            Write-LogMessage "✓ Energieplan ist bereits in Ordnung ($planName)" "SUCCESS"
        }

        Write-LogMessage "Tipp: Im Netzbetrieb den Windows-Leistungsregler (Akku-Symbol) auf 'Beste Leistung' stellen" "INFO"
        return $true
    } catch {
        Write-LogMessage "Fehler beim Energieplan: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# PHASE 6: DIENSTE (MINIMAL & SICHER)
# =====================================================================

function Optimize-Dienste {
    param([bool]$IstHDD)
    Write-LogMessage "=== PHASE 6: DIENSTE (minimal und sicher) ===" "INFO"
    try {
        # Nur unkritische Dienste - KEINE Sicherheits-, Netzwerk- oder Update-Dienste!
        $dienste = @(
            @{ Name = "DiagTrack";         Ziel = "Disabled"; Grund = "Telemetrie/Datensammlung" },
            @{ Name = "dmwappushservice";  Ziel = "Disabled"; Grund = "WAP-Push-Telemetrie" },
            @{ Name = "MapsBroker";        Ziel = "Manual";   Grund = "Offline-Karten-Downloads" },
            @{ Name = "RetailDemo";        Ziel = "Disabled"; Grund = "Einzelhandels-Demo-Modus" },
            @{ Name = "Fax";               Ziel = "Disabled"; Grund = "Fax-Dienst" }
        )

        # SysMain (früher Superfetch) NUR bei HDD deaktivieren:
        # auf HDDs verursacht es oft 100% Datenträger-Auslastung,
        # auf SSDs ist es harmlos bis nützlich.
        if ($IstHDD) {
            $dienste += @{ Name = "SysMain"; Ziel = "Disabled"; Grund = "verursacht auf HDDs oft 100% Datenträger-Auslastung" }
        }

        foreach ($d in $dienste) {
            $svc = Get-Service -Name $d.Name -ErrorAction SilentlyContinue
            if ($svc) {
                Stop-Service -Name $d.Name -Force -ErrorAction SilentlyContinue
                Set-Service -Name $d.Name -StartupType $d.Ziel -ErrorAction SilentlyContinue
                Write-LogMessage "✓ Dienst '$($d.Name)' → $($d.Ziel) ($($d.Grund))" "SUCCESS"
            }
        }

        Write-LogMessage "✓ Dienste-Optimierung abgeschlossen (Original-Zustand liegt im Backup: Dienste_Zustand.csv)" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Diensten: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# PHASE 7: BLOATWARE ENTFERNEN
# =====================================================================

function Remove-Bloatware {
    Write-LogMessage "=== PHASE 7: BLOATWARE ENTFERNEN ===" "INFO"
    Write-LogMessage "Behalten werden: Store, Fotos, Rechner, Kamera, WhatsApp, Spotify, Office, Phone Link" "INFO"
    try {
        $entfernenListe = @(
            "Microsoft.3DBuilder", "Microsoft.Microsoft3DViewer", "Microsoft.Print3D",
            "Microsoft.BingNews", "Microsoft.BingWeather", "Microsoft.BingFinance", "Microsoft.BingSports",
            "Microsoft.GetHelp", "Microsoft.Getstarted",
            "Microsoft.MicrosoftSolitaireCollection", "Microsoft.MixedReality.Portal",
            "Microsoft.People", "Microsoft.SkypeApp", "Microsoft.WindowsFeedbackHub",
            "Microsoft.ZuneVideo", "Microsoft.WindowsMaps", "Microsoft.Messaging",
            "Microsoft.OneConnect", "Microsoft.Wallet", "MicrosoftTeams",
            "king.com.CandyCrushSaga", "king.com.CandyCrushSodaSaga",
            "*Netflix*", "*Facebook*", "*Twitter*", "*Disney*", "*TikTok*"
        )

        $entfernt = 0
        $alleProvisioned = Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
        foreach ($app in $entfernenListe) {
            $pakete = Get-AppxPackage -AllUsers -Name $app -ErrorAction SilentlyContinue
            foreach ($paket in $pakete) {
                Remove-AppxPackage -Package $paket.PackageFullName -AllUsers -ErrorAction SilentlyContinue
                $entfernt++
                Write-LogMessage "✓ Entfernt: $($paket.Name)" "SUCCESS"
            }
            $alleProvisioned | Where-Object { $_.DisplayName -like $app } |
                ForEach-Object {
                    Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue | Out-Null
                }
        }

        if ($entfernt -eq 0) {
            Write-LogMessage "Keine Bloatware-Apps (mehr) gefunden" "INFO"
        } else {
            Write-LogMessage "✓ $entfernt Bloatware-Apps entfernt" "SUCCESS"
        }

        Write-LogMessage "Hinweis: Vorinstallierte Antivirus-Testversionen (McAfee/Norton) bitte MANUELL deinstallieren:" "WARNING"
        Write-LogMessage "  Einstellungen → Apps → Installierte Apps (die bremsen doppelt, Defender reicht!)" "WARNING"
        return $true
    } catch {
        Write-LogMessage "Fehler bei Bloatware-Entfernung: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# ABSCHLUSSBERICHT
# =====================================================================

function Write-Abschlussbericht {
    param(
        [PSCustomObject]$SystemInfo,
        [System.Collections.IDictionary]$Ergebnisse,
        [double]$FreigegebenMB,
        [string]$BackupPfad
    )

    $zeilen = New-Object System.Collections.Generic.List[string]
    $zeilen.Add("=====================================================================")
    $zeilen.Add("LAPTOP-OPTIMIERUNG - BERICHT vom $(Get-Date -Format 'dd.MM.yyyy HH:mm')")
    $zeilen.Add("=====================================================================")
    $zeilen.Add("")
    $zeilen.Add("SYSTEM:")
    $zeilen.Add("  $($SystemInfo.OSName) (Build $($SystemInfo.OSBuild))")
    $zeilen.Add("  CPU: $($SystemInfo.CPU)")
    $zeilen.Add("  RAM: $($SystemInfo.RAMGesamtGB) GB (Auslastung bei Analyse: $($SystemInfo.RAMAuslastungProzent)%)")
    $zeilen.Add("  Systemlaufwerk: $($SystemInfo.LaufwerkTyp) - $($SystemInfo.FreiGB) GB frei")
    $zeilen.Add("")
    $zeilen.Add("DIAGNOSE (nach Wichtigkeit sortiert):")
    $sortierung = @{ "KRITISCH" = 0; "HOCH" = 1; "MITTEL" = 2; "INFO" = 3 }
    if ($script:Befunde.Count -eq 0) {
        $zeilen.Add("  Keine offensichtlichen Bremsen gefunden.")
    }
    foreach ($b in ($script:Befunde | Sort-Object { $sortierung[$_.Schwere] })) {
        $zeilen.Add("  [$($b.Schwere)] $($b.Titel)")
        $zeilen.Add("     Empfehlung: $($b.Empfehlung)")
    }
    $zeilen.Add("")

    if ($Ergebnisse) {
        $zeilen.Add("DURCHGEFÜHRTE OPTIMIERUNGEN:")
        foreach ($e in $Ergebnisse.GetEnumerator()) {
            $status = if ($e.Value) { "OK" } else { "FEHLER (siehe Log)" }
            $zeilen.Add("  - $($e.Key): $status")
        }
        $zeilen.Add("")
        $zeilen.Add("FREIGEGEBENER SPEICHERPLATZ: $([math]::Round($FreigegebenMB)) MB")
        if ($script:AutostartDeaktiviert -and $script:AutostartDeaktiviert.Count -gt 0) {
            $zeilen.Add("DEAKTIVIERTE AUTOSTARTS: $($script:AutostartDeaktiviert -join ', ')")
            $zeilen.Add("  (Wiederaktivieren: Task-Manager → Autostart → Rechtsklick → Aktivieren)")
        }
        if ($BackupPfad) {
            $zeilen.Add("BACKUP: $BackupPfad")
        }
        $zeilen.Add("")
    }

    $zeilen.Add("NÄCHSTE SCHRITTE (MANUELL):")
    $zeilen.Add("  1. NEUSTART durchführen (Start → Ein/Aus → 'Neu starten', NICHT nur zuklappen!)")
    $zeilen.Add("  2. Windows Update ausführen bis 'Auf dem neuesten Stand' erscheint")
    $zeilen.Add("  3. Windows-Sicherheit → Vollständige Virenprüfung laufen lassen")
    $zeilen.Add("  4. Einstellungen → Apps: alte/ungenutzte Programme deinstallieren")
    $zeilen.Add("  5. Lüftungsschlitze prüfen/reinigen - Staub = Hitze = Drosselung = langsam")
    if ($SystemInfo.IstHDD) {
        $zeilen.Add("  6. WICHTIGSTER TIPP: SSD einbauen! Bei einer HDD bringt keine Software so viel wie eine SSD.")
    }
    if ($SystemInfo.RAMGesamtGB -lt 7.5) {
        $zeilen.Add("  7. RAM auf mindestens 8-16 GB aufrüsten")
    }
    $zeilen.Add("")
    $zeilen.Add("Vollständiges Log: $logFile")

    $zeilen | Out-File -FilePath $reportFile -Encoding UTF8
    Write-LogMessage "✓ Bericht gespeichert: $reportFile" "SUCCESS"
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   LAPTOP SPEED OPTIMIZATION" -ForegroundColor Green
Write-Host "   Analyse + Bereinigung + Beschleunigung (laptop-sicher)" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🔍 WAS DIESES SKRIPT MACHT:" -ForegroundColor Yellow
Write-Host "• Findet heraus, WARUM der Laptop langsam ist (Diagnose)" -ForegroundColor Yellow
Write-Host "• Löscht Temp-Dateien, Update- und Thumbnail-Caches" -ForegroundColor Yellow
Write-Host "• Deaktiviert Autostart-Bremsen (umkehrbar im Task-Manager)" -ForegroundColor Yellow
Write-Host "• Reduziert visuelle Effekte, Werbung und Hintergrund-Ballast" -ForegroundColor Yellow
Write-Host "• Entfernt Bloatware (behält WhatsApp, Spotify, Office & Co.)" -ForegroundColor Yellow
Write-Host ""
Write-Host "🛡️  WAS ES BEWUSST NICHT MACHT:" -ForegroundColor Cyan
Write-Host "• Kein Eingriff in Defender, Firewall oder Updates" -ForegroundColor Green
Write-Host "• Keine Thermal-/Übertaktungs-Tweaks (Laptop braucht Hitzeschutz!)" -ForegroundColor Green
Write-Host "• Keine gefährlichen Registry-Hacks ohne Backup" -ForegroundColor Green
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

$nurAnalyse = $AnalyseOnly
if (-not $QuietMode -and -not $AnalyseOnly) {
    Write-Host "Was möchtest du tun?" -ForegroundColor Yellow
    Write-Host "  [1] Nur ANALYSE (ändert nichts - zeigt, warum der Laptop langsam ist)" -ForegroundColor White
    Write-Host "  [2] Komplette OPTIMIERUNG (Analyse + alle Bereinigungen)" -ForegroundColor White
    Write-Host "  [3] Abbrechen" -ForegroundColor White
    $auswahl = Read-Host "Auswahl (1/2/3)"
    switch ($auswahl) {
        "1" { $nurAnalyse = $true }
        "2" { $nurAnalyse = $false }
        default {
            Write-LogMessage "Abgebrochen durch Benutzer" "INFO"
            exit 0
        }
    }
}

Write-LogMessage "=== Laptop Speed Optimization gestartet ===" "INFO"

# Phase 1: Analyse (immer)
$systemInfo = Get-SystemAnalyse
Show-Befunde

if ($nurAnalyse) {
    Write-Abschlussbericht -SystemInfo $systemInfo -Ergebnisse $null -FreigegebenMB 0 -BackupPfad $null
    Write-Host "Nur-Analyse-Modus: Es wurde NICHTS verändert." -ForegroundColor Green
    Write-Host "Bericht liegt auf dem Desktop: $reportFile" -ForegroundColor Cyan
    if (-not $QuietMode) { pause }
    exit 0
}

# Backup vor allen Änderungen
$backupPfad = New-SystemBackup

# Freien Speicher vor der Bereinigung messen
$freiVorher = (Get-PSDrive C).Free

# Phasen 2-7 ausführen
$ergebnisse = [ordered]@{
    "Temp-Dateien"          = Clear-TempDateien
    "Update-Cache"          = Clear-UpdateCache
    "Thumbnail-Cache"       = Clear-ThumbnailCache
    "Tiefenbereinigung"     = Invoke-TiefenBereinigung
    "Storage Sense"         = Enable-StorageSense
    "Autostart"             = Optimize-Autostart
    "Visuelle Effekte"      = Optimize-VisuelleEffekte
    "Windows-Einstellungen" = Optimize-WindowsEinstellungen
    "Energieplan"           = Optimize-Energieplan
    "Dienste"               = Optimize-Dienste -IstHDD $systemInfo.IstHDD
    "Bloatware"             = Remove-Bloatware
}

$freigegebenMB = [math]::Max(0, ((Get-PSDrive C).Free - $freiVorher) / 1MB)

# Ergebnisse anzeigen
Write-Host ""
Write-Host "================================================================" -ForegroundColor Green
Write-Host "   LAPTOP-OPTIMIERUNG ABGESCHLOSSEN" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Green
Write-LogMessage "=== Laptop Speed Optimization abgeschlossen ===" "INFO"

Write-Host ""
Write-Host "ERGEBNISSE:" -ForegroundColor Yellow
foreach ($e in $ergebnisse.GetEnumerator()) {
    $status = if ($e.Value) { "✓ Erfolgreich" } else { "✗ Fehler" }
    $farbe = if ($e.Value) { "Green" } else { "Red" }
    Write-Host "• $($e.Key): $status" -ForegroundColor $farbe
}
Write-Host ""
Write-Host ("💾 Freigegebener Speicherplatz: {0} MB" -f [math]::Round($freigegebenMB)) -ForegroundColor Cyan

Write-Abschlussbericht -SystemInfo $systemInfo -Ergebnisse $ergebnisse -FreigegebenMB $freigegebenMB -BackupPfad $backupPfad

Write-Host ""
Write-Host "WICHTIGSTE NÄCHSTE SCHRITTE:" -ForegroundColor Cyan
Write-Host "1. JETZT NEU STARTEN (echter Neustart, nicht nur Deckel zu!)" -ForegroundColor Yellow
Write-Host "2. Windows Update komplett durchlaufen lassen" -ForegroundColor Yellow
Write-Host "3. Vollständigen Virenscan laufen lassen" -ForegroundColor Yellow
Write-Host "4. Bericht auf dem Desktop lesen: Laptop_Optimierung_Bericht_*.txt" -ForegroundColor Yellow
if ($systemInfo.IstHDD) {
    Write-Host ""
    Write-Host "🚨 DEIN LAPTOP HAT EINE HDD: Eine SSD (ab ~30-50 EUR) macht ihn 5-10x schneller." -ForegroundColor Red
    Write-Host "   Das ist mit Abstand die wirksamste Maßnahme - keine Software ersetzt sie!" -ForegroundColor Red
}
if ($backupPfad) {
    Write-Host ""
    Write-Host "🔄 BACKUP VERFÜGBAR: $backupPfad" -ForegroundColor Cyan
}
Write-Host "Log gespeichert: $logFile" -ForegroundColor Cyan

if (-not $QuietMode) {
    Write-Host ""
    $neustart = Read-Host "Möchtest du jetzt neu starten? (empfohlen) (j/n)"
    if ($neustart -eq 'j' -or $neustart -eq 'J') {
        Write-LogMessage "Neustart initiiert" "INFO"
        Restart-Computer -Force
    } else {
        Write-Host ""
        Write-Host "⚠️  WICHTIG: Bitte zeitnah neu starten, damit alle Änderungen wirken!" -ForegroundColor Yellow
    }
}

Write-LogMessage "Script beendet" "INFO"
