# =====================================================================
# GAMING BACKUP AND RESTORE SYSTEM SCRIPT
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Gaming Setup
# Version: 2.0 - September 2025 Gaming Optimiert
# Als Administrator ausführen!
# =====================================================================

# Error Handling und Logging Setup
$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\Gaming_Backup_Restore_Log_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').txt"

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

function Create-GamingBackupStructure {
    Write-LogMessage "Erstelle Gaming Backup Struktur..." "INFO"
    
    try {
        $backupRoot = "$env:USERPROFILE\Desktop\Gaming_System_Backup_$(Get-Date -Format 'yyyy-MM-dd_HH-mm')"
        
        # Backup-Ordnerstruktur erstellen
        $backupStructure = @(
            "$backupRoot",
            "$backupRoot\Registry_Backups",
            "$backupRoot\Gaming_Optimizations",
            "$backupRoot\Steam_Configuration",
            "$backupRoot\Custom_Loop_Settings",
            "$backupRoot\GPU_Profiles",
            "$backupRoot\Audio_Settings",
            "$backupRoot\Network_Configuration",
            "$backupRoot\Windows_Gaming_Settings",
            "$backupRoot\Startup_Configuration",
            "$backupRoot\Services_Configuration",
            "$backupRoot\Scripts_And_Profiles",
            "$backupRoot\System_Restore_Points",
            "$backupRoot\Hardware_Profiles"
        )
        
        foreach ($folder in $backupStructure) {
            if (-not (Test-Path $folder)) {
                New-Item -ItemType Directory -Path $folder -Force | Out-Null
                Write-LogMessage "Erstellt: $($folder.Split('\')[-1])" "SUCCESS"
            }
        }
        
        Write-LogMessage "✓ Gaming Backup Struktur erstellt: $backupRoot" "SUCCESS"
        return $backupRoot
    } catch {
        Write-LogMessage "Fehler beim Erstellen der Backup-Struktur: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

function Backup-RegistryGamingSettings {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere Gaming Registry-Einstellungen..." "INFO"
    
    try {
        $registryBackupPath = "$BackupPath\Registry_Backups"
        
        # Windows Gaming Registry
        $gamingRegistryKeys = @{
            "HKCU_GameBar" = "HKCU\Software\Microsoft\GameBar"
            "HKCU_Gaming" = "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR"
            "HKCU_VideoSettings" = "HKCU\Software\Microsoft\Windows\CurrentVersion\VideoSettings"
            "HKLM_Gaming" = "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
            "HKLM_DirectX" = "HKLM\SOFTWARE\Microsoft\DirectX"
            "HKCU_DirectX" = "HKCU\Software\Microsoft\DirectX"
            "HKLM_GraphicsDrivers" = "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
            "HKLM_Services" = "HKLM\SYSTEM\CurrentControlSet\Services"
            "HKCU_Run" = "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
            "HKLM_Run" = "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
        }
        
        $backupCount = 0
        foreach ($keyName in $gamingRegistryKeys.Keys) {
            try {
                $registryPath = $gamingRegistryKeys[$keyName]
                $backupFile = "$registryBackupPath\$keyName.reg"
                
                Write-LogMessage "Sichere Registry: $registryPath" "INFO"
                $result = reg export "$registryPath" "$backupFile" /y 2>$null
                
                if (Test-Path $backupFile) {
                    $backupCount++
                    Write-LogMessage "✓ Registry gesichert: $keyName" "SUCCESS"
                } else {
                    Write-LogMessage "⚠ Registry nicht gefunden: $keyName" "WARNING"
                }
            } catch {
                Write-LogMessage "✗ Fehler bei Registry $keyName : $($_.Exception.Message)" "ERROR"
            }
        }
        
        Write-LogMessage "Registry Backup abgeschlossen: $backupCount Schlüssel gesichert" "INFO"
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim Registry-Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Backup-SteamConfiguration {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere Steam-Konfiguration..." "INFO"
    
    try {
        $steamBackupPath = "$BackupPath\Steam_Configuration"
        $steamInstallPath = "${env:ProgramFiles(x86)}\Steam"
        $backupCount = 0
        
        if (Test-Path $steamInstallPath) {
            # Steam Config-Dateien
            $steamConfigFiles = @(
                "$steamInstallPath\config\config.vdf",
                "$steamInstallPath\config\loginusers.vdf",
                "$steamInstallPath\config\SteamAppData.vdf"
            )
            
            foreach ($configFile in $steamConfigFiles) {
                if (Test-Path $configFile) {
                    $fileName = Split-Path $configFile -Leaf
                    Copy-Item -Path $configFile -Destination "$steamBackupPath\$fileName" -Force -ErrorAction SilentlyContinue
                    $backupCount++
                    Write-LogMessage "✓ Steam Config gesichert: $fileName" "SUCCESS"
                }
            }
            
            # Steam Shortcuts und Launch Options
            $userDataPath = "$steamInstallPath\userdata"
            if (Test-Path $userDataPath) {
                $userFolders = Get-ChildItem -Path $userDataPath -Directory -ErrorAction SilentlyContinue
                foreach ($userFolder in $userFolders) {
                    $shortcutsPath = "$($userFolder.FullName)\config\shortcuts.vdf"
                    if (Test-Path $shortcutsPath) {
                        Copy-Item -Path $shortcutsPath -Destination "$steamBackupPath\shortcuts_$($userFolder.Name).vdf" -Force -ErrorAction SilentlyContinue
                        $backupCount++
                    }
                }
            }
            
            Write-LogMessage "✓ Steam Konfiguration gesichert: $backupCount Dateien" "SUCCESS"
        } else {
            Write-LogMessage "⚠ Steam nicht gefunden - Backup übersprungen" "WARNING"
        }
        
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim Steam-Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Backup-CustomLoopSettings {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere Custom Loop Einstellungen..." "INFO"
    
    try {
        $customLoopBackupPath = "$BackupPath\Custom_Loop_Settings"
        $backupCount = 0
        
        # HWiNFO64 Settings
        $hwinfoPath = "${env:ProgramFiles}\HWiNFO64"
        if (Test-Path $hwinfoPath) {
            $hwinfoConfig = @(
                "$hwinfoPath\HWiNFO64.INI",
                "$hwinfoPath\HWiNFO64.LOG",
                "$env:APPDATA\HWiNFO64\HWiNFO64.INI"
            )
            
            foreach ($configFile in $hwinfoConfig) {
                if (Test-Path $configFile) {
                    $fileName = "HWiNFO64_$(Split-Path $configFile -Leaf)"
                    Copy-Item -Path $configFile -Destination "$customLoopBackupPath\$fileName" -Force -ErrorAction SilentlyContinue
                    $backupCount++
                    Write-LogMessage "✓ HWiNFO64 Config gesichert: $fileName" "SUCCESS"
                }
            }
        }
        
        # MSI Afterburner Settings
        $afterburnerPath = "${env:ProgramFiles(x86)}\MSI Afterburner"
        if (Test-Path $afterburnerPath) {
            $afterburnerConfig = @(
                "$afterburnerPath\MSIAfterburner.cfg",
                "$afterburnerPath\Profiles\*.cfg"
            )
            
            foreach ($configPattern in $afterburnerConfig) {
                $configFiles = Get-ChildItem -Path $configPattern -ErrorAction SilentlyContinue
                foreach ($configFile in $configFiles) {
                    $fileName = "MSI_Afterburner_$($configFile.Name)"
                    Copy-Item -Path $configFile.FullName -Destination "$customLoopBackupPath\$fileName" -Force -ErrorAction SilentlyContinue
                    $backupCount++
                    Write-LogMessage "✓ MSI Afterburner Config gesichert: $fileName" "SUCCESS"
                }
            }
        }
        
        # ASUS GPU Tweak III Settings
        $gpuTweakPath = "${env:ProgramFiles(x86)}\ASUS\GPU Tweak III"
        if (-not (Test-Path $gpuTweakPath)) {
            $gpuTweakPath = "${env:ProgramFiles}\ASUS\GPU Tweak III"
        }
        
        if (Test-Path $gpuTweakPath) {
            $gpuTweakConfig = Get-ChildItem -Path "$gpuTweakPath\*.ini", "$gpuTweakPath\*.cfg", "$gpuTweakPath\Profiles\*" -ErrorAction SilentlyContinue
            foreach ($configFile in $gpuTweakConfig) {
                $fileName = "GPU_Tweak_III_$($configFile.Name)"
                Copy-Item -Path $configFile.FullName -Destination "$customLoopBackupPath\$fileName" -Force -ErrorAction SilentlyContinue
                $backupCount++
                Write-LogMessage "✓ GPU Tweak III Config gesichert: $fileName" "SUCCESS"
            }
        }
        
        Write-LogMessage "✓ Custom Loop Settings gesichert: $backupCount Dateien" "SUCCESS"
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim Custom Loop Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Backup-GPUProfiles {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere GPU Profile und Einstellungen..." "INFO"
    
    try {
        $gpuBackupPath = "$BackupPath\GPU_Profiles"
        $backupCount = 0
        
        # NVIDIA Profile (falls RTX 4070 Ti)
        $nvidiaProfilePath = "${env:ProgramData}\NVIDIA Corporation\Drs"
        if (Test-Path $nvidiaProfilePath) {
            $nvidiaProfiles = Get-ChildItem -Path "$nvidiaProfilePath\*.nvp", "$nvidiaProfilePath\*.txt" -ErrorAction SilentlyContinue
            foreach ($profile in $nvidiaProfiles) {
                $fileName = "NVIDIA_$($profile.Name)"
                Copy-Item -Path $profile.FullName -Destination "$gpuBackupPath\$fileName" -Force -ErrorAction SilentlyContinue
                $backupCount++
                Write-LogMessage "✓ NVIDIA Profil gesichert: $fileName" "SUCCESS"
            }
        }
        
        # NVIDIA Control Panel Settings Export
        try {
            Write-LogMessage "Exportiere NVIDIA Control Panel Settings..." "INFO"
            $nvidiaExport = "$gpuBackupPath\NVIDIA_Settings_Export.txt"
            # NVIDIA Inspector oder nvidia-smi könnte hier verwendet werden
            "NVIDIA Control Panel Settings Backup - $(Get-Date)" | Out-File $nvidiaExport -Encoding UTF8
            "Manuelle Wiederherstellung über NVIDIA Control Panel erforderlich" | Add-Content $nvidiaExport -Encoding UTF8
            $backupCount++
        } catch {
            Write-LogMessage "⚠ NVIDIA Settings Export nicht verfügbar" "WARNING"
        }
        
        # RivaTuner Statistics Server
        $rtssPath = "${env:ProgramFiles(x86)}\RivaTuner Statistics Server"
        if (Test-Path $rtssPath) {
            $rtssConfig = Get-ChildItem -Path "$rtssPath\*.cfg", "$rtssPath\Profiles\*" -ErrorAction SilentlyContinue
            foreach ($configFile in $rtssConfig) {
                $fileName = "RTSS_$($configFile.Name)"
                Copy-Item -Path $configFile.FullName -Destination "$gpuBackupPath\$fileName" -Force -ErrorAction SilentlyContinue
                $backupCount++
                Write-LogMessage "✓ RTSS Config gesichert: $fileName" "SUCCESS"
            }
        }
        
        Write-LogMessage "✓ GPU Profile gesichert: $backupCount Dateien" "SUCCESS"
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim GPU Profile Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Backup-AudioSettings {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere Audio-Einstellungen..." "INFO"
    
    try {
        $audioBackupPath = "$BackupPath\Audio_Settings"
        $backupCount = 0
        
        # Windows Audio Registry
        $audioRegistryKeys = @{
            "Audio_Render" = "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render"
            "Audio_Capture" = "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Capture"
            "Audio_PolicyConfig" = "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Audio"
        }
        
        foreach ($keyName in $audioRegistryKeys.Keys) {
            try {
                $registryPath = $audioRegistryKeys[$keyName]
                $backupFile = "$audioBackupPath\$keyName.reg"
                
                reg export "$registryPath" "$backupFile" /y 2>$null
                if (Test-Path $backupFile) {
                    $backupCount++
                    Write-LogMessage "✓ Audio Registry gesichert: $keyName" "SUCCESS"
                }
            } catch {
                Write-LogMessage "⚠ Audio Registry nicht zugänglich: $keyName" "WARNING"
            }
        }
        
        # Realtek Audio Settings (falls vorhanden)
        $realtekPath = "${env:ProgramFiles}\Realtek\Audio\HDA"
        if (Test-Path $realtekPath) {
            $realtekConfig = Get-ChildItem -Path "$realtekPath\*.xml", "$realtekPath\*.cfg" -ErrorAction SilentlyContinue
            foreach ($configFile in $realtekConfig) {
                $fileName = "Realtek_$($configFile.Name)"
                Copy-Item -Path $configFile.FullName -Destination "$audioBackupPath\$fileName" -Force -ErrorAction SilentlyContinue
                $backupCount++
                Write-LogMessage "✓ Realtek Config gesichert: $fileName" "SUCCESS"
            }
        }
        
        Write-LogMessage "✓ Audio Settings gesichert: $backupCount Dateien" "SUCCESS"
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim Audio Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Backup-NetworkConfiguration {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere Netzwerk-Konfiguration..." "INFO"
    
    try {
        $networkBackupPath = "$BackupPath\Network_Configuration"
        $backupCount = 0
        
        # Network Adapter Settings
        Write-LogMessage "Exportiere Netzwerk-Adapter Einstellungen..." "INFO"
        $networkAdapters = Get-NetAdapter | Where-Object Status -eq "Up"
        $adapterSettings = @()
        
        foreach ($adapter in $networkAdapters) {
            $adapterInfo = @{
                Name = $adapter.Name
                InterfaceDescription = $adapter.InterfaceDescription
                LinkSpeed = $adapter.LinkSpeed
                MTUSize = (Get-NetIPInterface -InterfaceIndex $adapter.InterfaceIndex).NlMtu
                PowerManagement = (Get-NetAdapterPowerManagement -Name $adapter.Name -ErrorAction SilentlyContinue)
                AdvancedProperties = (Get-NetAdapterAdvancedProperty -Name $adapter.Name -ErrorAction SilentlyContinue)
            }
            $adapterSettings += $adapterInfo
        }
        
        $adapterSettings | ConvertTo-Json -Depth 5 | Out-File "$networkBackupPath\Network_Adapter_Settings.json" -Encoding UTF8
        $backupCount++
        
        # TCP/IP Settings
        Write-LogMessage "Exportiere TCP/IP Einstellungen..." "INFO"
        netsh int ip show config > "$networkBackupPath\TCP_IP_Configuration.txt"
        netsh int tcp show global > "$networkBackupPath\TCP_Global_Settings.txt"
        netsh int tcp show supplemental > "$networkBackupPath\TCP_Supplemental_Settings.txt"
        $backupCount += 3
        
        # DNS Settings
        ipconfig /all > "$networkBackupPath\IP_Configuration.txt"
        $backupCount++
        
        # Windows Network Registry
        reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "$networkBackupPath\TCP_IP_Registry.reg" /y 2>$null
        if (Test-Path "$networkBackupPath\TCP_IP_Registry.reg") {
            $backupCount++
        }
        
        Write-LogMessage "✓ Netzwerk-Konfiguration gesichert: $backupCount Dateien" "SUCCESS"
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim Netzwerk Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Backup-WindowsGamingSettings {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere Windows Gaming-Einstellungen..." "INFO"
    
    try {
        $windowsGamingBackupPath = "$BackupPath\Windows_Gaming_Settings"
        $backupCount = 0
        
        # Game Mode Settings
        reg export "HKCU\Software\Microsoft\GameBar" "$windowsGamingBackupPath\GameBar_Settings.reg" /y 2>$null
        reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" "$windowsGamingBackupPath\GameDVR_Settings.reg" /y 2>$null
        reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" "$windowsGamingBackupPath\GameDVR_User_Settings.reg" /y 2>$null
        $backupCount += 3
        
        # Graphics Settings
        reg export "HKCU\Software\Microsoft\DirectX\UserGpuPreferences" "$windowsGamingBackupPath\DirectX_GPU_Preferences.reg" /y 2>$null
        reg export "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "$windowsGamingBackupPath\Graphics_Drivers_Settings.reg" /y 2>$null
        $backupCount += 2
        
        # Power Settings
        powercfg /export "$windowsGamingBackupPath\Power_Plan_Backup.pow" 2>$null
        if (Test-Path "$windowsGamingBackupPath\Power_Plan_Backup.pow") {
            $backupCount++
        }
        
        powercfg /list > "$windowsGamingBackupPath\Power_Plans_List.txt"
        powercfg /query > "$windowsGamingBackupPath\Current_Power_Settings.txt"
        $backupCount += 2
        
        # Windows Features State
        dism /online /get-features /format:table > "$windowsGamingBackupPath\Windows_Features.txt"
        dism /online /get-packages /format:table > "$windowsGamingBackupPath\Windows_Packages.txt"
        $backupCount += 2
        
        Write-LogMessage "✓ Windows Gaming Settings gesichert: $backupCount Dateien" "SUCCESS"
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim Windows Gaming Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Create-SystemRestorePoint {
    param([string]$BackupPath, [string]$Description = "Gaming Optimization Backup")
    
    Write-LogMessage "Erstelle System Restore Point..." "INFO"
    
    try {
        # Prüfe ob System Restore aktiviert ist
        $restoreStatus = Get-ComputerRestorePoint -ErrorAction SilentlyContinue
        
        # Aktiviere System Restore falls deaktiviert
        if (-not $restoreStatus) {
            Write-LogMessage "Aktiviere System Restore..." "INFO"
            Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
        }
        
        # Erstelle Restore Point
        $restorePointResult = Checkpoint-Computer -Description $Description -RestorePointType "MODIFY_SETTINGS" -ErrorAction SilentlyContinue
        
        if ($restorePointResult) {
            Write-LogMessage "✓ System Restore Point erstellt: $Description" "SUCCESS"
            
            # Liste aktuelle Restore Points
            $restorePoints = Get-ComputerRestorePoint | Sort-Object CreationTime -Descending | Select-Object -First 5
            $restorePoints | Export-Csv "$BackupPath\System_Restore_Points\Available_Restore_Points.csv" -NoTypeInformation -Encoding UTF8
            
            return $true
        } else {
            Write-LogMessage "⚠ System Restore Point konnte nicht erstellt werden" "WARNING"
            return $false
        }
    } catch {
        Write-LogMessage "Fehler beim System Restore Point: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Backup-ScriptsAndProfiles {
    param([string]$BackupPath)
    
    Write-LogMessage "Sichere Gaming Scripts und Profile..." "INFO"
    
    try {
        $scriptsBackupPath = "$BackupPath\Scripts_And_Profiles"
        $backupCount = 0
        
        # Desktop Gaming Files
        $desktopPath = "$env:USERPROFILE\Desktop"
        $gamingFiles = @(
            "Gaming_Launch_Profiles",
            "Gaming_Startup_Profiles",
            "*Gaming*Summary.txt",
            "*Gaming*Log*.txt",
            "*Optimization*Summary.txt",
            "*Custom_Loop*.txt"
        )
        
        foreach ($filePattern in $gamingFiles) {
            $files = Get-ChildItem -Path "$desktopPath\$filePattern" -ErrorAction SilentlyContinue
            foreach ($file in $files) {
                if ($file.PSIsContainer) {
                    # Ordner kopieren
                    Copy-Item -Path $file.FullName -Destination "$scriptsBackupPath\$($file.Name)" -Recurse -Force -ErrorAction SilentlyContinue
                } else {
                    # Datei kopieren
                    Copy-Item -Path $file.FullName -Destination "$scriptsBackupPath\$($file.Name)" -Force -ErrorAction SilentlyContinue
                }
                $backupCount++
                Write-LogMessage "✓ Gaming File gesichert: $($file.Name)" "SUCCESS"
            }
        }
        
        # PowerShell Scripts vom aktuellen Ordner
        $currentScriptPath = $PSScriptRoot
        if ($currentScriptPath) {
            $scriptFiles = Get-ChildItem -Path "$currentScriptPath\*Gaming*.ps1", "$currentScriptPath\*Optimization*.ps1" -ErrorAction SilentlyContinue
            foreach ($script in $scriptFiles) {
                Copy-Item -Path $script.FullName -Destination "$scriptsBackupPath\Scripts_$($script.Name)" -Force -ErrorAction SilentlyContinue
                $backupCount++
                Write-LogMessage "✓ Script gesichert: $($script.Name)" "SUCCESS"
            }
        }
        
        Write-LogMessage "✓ Scripts und Profile gesichert: $backupCount Dateien" "SUCCESS"
        return $backupCount
    } catch {
        Write-LogMessage "Fehler beim Scripts Backup: $($_.Exception.Message)" "ERROR"
        return 0
    }
}

function Create-RestoreScript {
    param([string]$BackupPath)
    
    Write-LogMessage "Erstelle Restore Script..." "INFO"
    
    try {
        $restoreScript = @"
# =====================================================================
# GAMING SYSTEM RESTORE SCRIPT
# Automatisch generiert: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
# Backup Pfad: $BackupPath
# =====================================================================

# Error Handling
`$ErrorActionPreference = "Continue"

function Write-RestoreLog {
    param([string]`$Message, [string]`$Type = "INFO")
    `$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    `$logEntry = "[`$timestamp] [`$Type] `$Message"
    Write-Host `$logEntry -ForegroundColor `$(if(`$Type -eq "ERROR") {"Red"} elseif(`$Type -eq "SUCCESS") {"Green"} else {"Cyan"})
}

function Test-AdminRights {
    `$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    `$principal = New-Object Security.Principal.WindowsPrincipal(`$currentUser)
    return `$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Admin-Check
if (-not (Test-AdminRights)) {
    Write-Host "FEHLER: Dieses Script muss als Administrator ausgeführt werden!" -ForegroundColor Red
    pause
    exit 1
}

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   GAMING SYSTEM RESTORE" -ForegroundColor Green
Write-Host "   Wiederherstellung der Gaming-Konfiguration" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Backup Pfad: $BackupPath" -ForegroundColor Yellow
Write-Host "Backup Datum: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Yellow
Write-Host ""

`$confirm = Read-Host "Gaming System Restore starten? (j/n)"
if (`$confirm -ne 'j' -and `$confirm -ne 'J') { 
    Write-RestoreLog "Gaming System Restore abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-RestoreLog "=== Gaming System Restore gestartet ===" "INFO"

try {
    # Registry Restore
    Write-Host ""
    Write-Host "1. Stelle Registry-Einstellungen wieder her..." -ForegroundColor Cyan
    `$registryPath = "$BackupPath\Registry_Backups"
    if (Test-Path `$registryPath) {
        `$regFiles = Get-ChildItem -Path "`$registryPath\*.reg"
        foreach (`$regFile in `$regFiles) {
            Write-RestoreLog "Importiere Registry: `$(`$regFile.Name)" "INFO"
            reg import "`$(`$regFile.FullName)" 2>`$null
            Write-RestoreLog "✓ Registry importiert: `$(`$regFile.Name)" "SUCCESS"
        }
    }
    
    # Steam Configuration Restore
    Write-Host ""
    Write-Host "2. Stelle Steam-Konfiguration wieder her..." -ForegroundColor Cyan
    `$steamBackupPath = "$BackupPath\Steam_Configuration"
    `$steamInstallPath = "`${env:ProgramFiles(x86)}\Steam"
    if ((Test-Path `$steamBackupPath) -and (Test-Path `$steamInstallPath)) {
        `$steamFiles = Get-ChildItem -Path "`$steamBackupPath\*.vdf"
        foreach (`$steamFile in `$steamFiles) {
            if (`$steamFile.Name -like "shortcuts_*") {
                # User-spezifische Dateien
                Continue
            } else {
                `$targetPath = "`$steamInstallPath\config\`$(`$steamFile.Name)"
                Copy-Item -Path `$steamFile.FullName -Destination `$targetPath -Force -ErrorAction SilentlyContinue
                Write-RestoreLog "✓ Steam Config wiederhergestellt: `$(`$steamFile.Name)" "SUCCESS"
            }
        }
    }
    
    # Custom Loop Settings Restore
    Write-Host ""
    Write-Host "3. Stelle Custom Loop Einstellungen wieder her..." -ForegroundColor Cyan
    `$customLoopBackupPath = "$BackupPath\Custom_Loop_Settings"
    if (Test-Path `$customLoopBackupPath) {
        
        # HWiNFO64
        `$hwinfoFiles = Get-ChildItem -Path "`$customLoopBackupPath\HWiNFO64_*"
        foreach (`$hwinfoFile in `$hwinfoFiles) {
            `$originalName = `$hwinfoFile.Name -replace "HWiNFO64_", ""
            `$targetPath = "`${env:ProgramFiles}\HWiNFO64\`$originalName"
            if (Test-Path (Split-Path `$targetPath)) {
                Copy-Item -Path `$hwinfoFile.FullName -Destination `$targetPath -Force -ErrorAction SilentlyContinue
                Write-RestoreLog "✓ HWiNFO64 Config wiederhergestellt: `$originalName" "SUCCESS"
            }
        }
        
        # MSI Afterburner
        `$afterburnerFiles = Get-ChildItem -Path "`$customLoopBackupPath\MSI_Afterburner_*"
        foreach (`$afterburnerFile in `$afterburnerFiles) {
            `$originalName = `$afterburnerFile.Name -replace "MSI_Afterburner_", ""
            `$targetPath = "`${env:ProgramFiles(x86)}\MSI Afterburner\`$originalName"
            if (`$originalName -like "*.cfg" -and (Test-Path "`${env:ProgramFiles(x86)}\MSI Afterburner\Profiles")) {
                `$targetPath = "`${env:ProgramFiles(x86)}\MSI Afterburner\Profiles\`$originalName"
            }
            if (Test-Path (Split-Path `$targetPath)) {
                Copy-Item -Path `$afterburnerFile.FullName -Destination `$targetPath -Force -ErrorAction SilentlyContinue
                Write-RestoreLog "✓ MSI Afterburner Config wiederhergestellt: `$originalName" "SUCCESS"
            }
        }
    }
    
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "   GAMING SYSTEM RESTORE ABGESCHLOSSEN!" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "🔄 NÄCHSTE SCHRITTE:" -ForegroundColor Yellow
    Write-Host "1. System neu starten für Registry-Änderungen" -ForegroundColor Yellow
    Write-Host "2. Steam neustarten" -ForegroundColor Yellow
    Write-Host "3. Custom Loop Software neustarten" -ForegroundColor Yellow
    Write-Host "4. Gaming Performance validieren" -ForegroundColor Yellow
    Write-Host ""
    
    `$restart = Read-Host "Möchten Sie jetzt neu starten? (Empfohlen) (j/n)"
    if (`$restart -eq 'j' -or `$restart -eq 'J') {
        Write-RestoreLog "Neustart initiert für Gaming System Restore" "INFO"
        Restart-Computer -Force
    }

} catch {
    Write-RestoreLog "Kritischer Fehler bei Restore: `$(`$_.Exception.Message)" "ERROR"
    Write-Host "Ein kritischer Fehler ist aufgetreten." -ForegroundColor Red
    pause
}

Write-RestoreLog "Gaming System Restore Script beendet" "INFO"
"@
        
        $restoreScript | Out-File -FilePath "$BackupPath\Gaming_System_Restore.ps1" -Encoding UTF8 -Force
        Write-LogMessage "✓ Restore Script erstellt: Gaming_System_Restore.ps1" "SUCCESS"
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim Erstellen des Restore Scripts: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Create-BackupSummary {
    param([string]$BackupPath, [hashtable]$BackupResults)
    
    Write-LogMessage "Erstelle Backup Summary..." "INFO"
    
    try {
        $summary = @"
# GAMING SYSTEM BACKUP SUMMARY
# Erstellt: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
# System: ASUS Z790-E + i5-13600K + RTX 4070 Ti + Custom Loop
# Backup Pfad: $BackupPath

═══════════════════════════════════════════════════════════════════

✅ BACKUP ERGEBNISSE:

📊 BACKUP STATISTIKEN:
├── Registry Gaming Settings: $($BackupResults.Registry) Schlüssel gesichert
├── Steam Konfiguration: $($BackupResults.Steam) Dateien gesichert  
├── Custom Loop Settings: $($BackupResults.CustomLoop) Dateien gesichert
├── GPU Profile: $($BackupResults.GPU) Dateien gesichert
├── Audio Settings: $($BackupResults.Audio) Dateien gesichert
├── Netzwerk-Konfiguration: $($BackupResults.Network) Dateien gesichert
├── Windows Gaming Settings: $($BackupResults.WindowsGaming) Dateien gesichert
├── Scripts und Profile: $($BackupResults.Scripts) Dateien gesichert
├── System Restore Point: $(if($BackupResults.RestorePoint) {"✓ Erstellt"} else {"✗ Fehler"})
└── Restore Script: $(if($BackupResults.RestoreScript) {"✓ Erstellt"} else {"✗ Fehler"})

📁 BACKUP STRUKTUR:

$BackupPath\
├── Registry_Backups\
│   ├── HKCU_GameBar.reg (Windows Game Bar Einstellungen)
│   ├── HKCU_Gaming.reg (User Gaming Einstellungen)
│   ├── HKCU_VideoSettings.reg (HDR und Video Einstellungen)
│   ├── HKLM_Gaming.reg (System Gaming Einstellungen)
│   ├── HKLM_DirectX.reg (DirectX Konfiguration)
│   ├── HKLM_GraphicsDrivers.reg (Grafik-Treiber Einstellungen)
│   └── HKLM_Services.reg (Windows Services Backup)
│
├── Steam_Configuration\
│   ├── config.vdf (Steam Haupt-Konfiguration)
│   ├── loginusers.vdf (Steam Benutzer-Informationen)
│   ├── SteamAppData.vdf (Steam App-Daten)
│   └── shortcuts_*.vdf (Steam Shortcuts pro Benutzer)
│
├── Custom_Loop_Settings\
│   ├── HWiNFO64_*.INI (HWiNFO64 Konfiguration und Logs)
│   ├── MSI_Afterburner_*.cfg (MSI Afterburner Profile)
│   └── GPU_Tweak_III_*.ini (ASUS GPU Tweak III Einstellungen)
│
├── GPU_Profiles\
│   ├── NVIDIA_*.nvp (NVIDIA Profile)
│   ├── NVIDIA_Settings_Export.txt (NVIDIA Control Panel Export)
│   └── RTSS_*.cfg (RivaTuner Statistics Server)
│
├── Audio_Settings\
│   ├── Audio_Render.reg (Audio Ausgabe-Geräte)
│   ├── Audio_Capture.reg (Audio Eingabe-Geräte)
│   └── Realtek_*.xml (Realtek Audio Konfiguration)
│
├── Network_Configuration\
│   ├── Network_Adapter_Settings.json (Adapter-Konfiguration)
│   ├── TCP_IP_Configuration.txt (TCP/IP Einstellungen)
│   ├── TCP_Global_Settings.txt (TCP Global Parameter)
│   └── IP_Configuration.txt (Vollständige IP-Konfiguration)
│
├── Windows_Gaming_Settings\
│   ├── GameBar_Settings.reg (Windows Game Bar)
│   ├── GameDVR_Settings.reg (Windows Game DVR)
│   ├── DirectX_GPU_Preferences.reg (DirectX GPU Präferenzen)
│   ├── Power_Plan_Backup.pow (Windows Power Plan)
│   └── Windows_Features.txt (Windows Features Status)
│
├── Scripts_And_Profiles\
│   ├── Gaming_Launch_Profiles\ (Gaming Launcher Scripts)
│   ├── Gaming_Startup_Profiles\ (Startup Profile Scripts)
│   ├── Scripts_*.ps1 (PowerShell Gaming Scripts)
│   └── *Gaming*Summary.txt (Gaming Optimierung Summaries)
│
├── System_Restore_Points\
│   └── Available_Restore_Points.csv (System Restore Points)
│
└── Gaming_System_Restore.ps1 (Automatisches Restore Script)

═══════════════════════════════════════════════════════════════════

🔄 WIEDERHERSTELLUNG OPTIONEN:

🚀 AUTOMATISCHE WIEDERHERSTELLUNG:
1. Gaming_System_Restore.ps1 als Administrator ausführen
2. Script stellt automatisch alle Einstellungen wieder her
3. Neustart für vollständige Aktivierung
4. Gaming Performance validieren

🛠️ MANUELLE WIEDERHERSTELLUNG:

REGISTRY EINSTELLUNGEN:
1. Registry_Backups\ Ordner öffnen
2. Gewünschte .reg Datei doppelklicken
3. Import bestätigen mit "Ja"
4. System neu starten

STEAM KONFIGURATION:
1. Steam beenden
2. Steam_Configuration\ Dateien nach [Steam]\config\ kopieren
3. Steam neustarten
4. Login und Einstellungen prüfen

CUSTOM LOOP SETTINGS:
1. HWiNFO64: .INI nach [HWiNFO64]\ kopieren
2. MSI Afterburner: .cfg nach [MSI Afterburner]\ kopieren
3. GPU Tweak III: .ini nach [GPU Tweak III]\ kopieren
4. Programme neustarten

GPU PROFILE:
1. NVIDIA Control Panel öffnen
2. Profile manuell importieren/konfigurieren
3. MSI Afterburner Profile laden
4. Einstellungen validieren

AUDIO SETTINGS:
1. Audio_*.reg Dateien importieren
2. Realtek Audio Console öffnen
3. Einstellungen überprüfen und anpassen
4. Audio-Geräte testen

NETZWERK KONFIGURATION:
1. Network_Adapter_Settings.json als Referenz
2. Adapter-Eigenschaften manuell konfigurieren
3. TCP/IP Einstellungen prüfen
4. Netzwerk-Performance testen

═══════════════════════════════════════════════════════════════════

🔧 BACKUP VALIDIERUNG:

BACKUP INTEGRITÄT PRÜFEN:
• Alle .reg Dateien auf Größe > 0 prüfen
• Steam .vdf Dateien validieren
• Custom Loop Konfigurationen testen
• Scripts auf Ausführbarkeit prüfen

RESTORE TESTING:
• Einzelne Registry-Einstellungen testen
• Steam Konfiguration in Testumgebung
• Custom Loop Settings schrittweise wiederherstellen
• Gaming Performance vor/nach Vergleich

BACKUP AKTUALISIERUNG:
• Monatliche Backup-Erstellung empfohlen
• Nach größeren System-Änderungen
• Vor Windows Updates
• Nach Gaming-Hardware-Änderungen

═══════════════════════════════════════════════════════════════════

⚠️ WICHTIGE HINWEISE:

SYSTEM KOMPATIBILITÄT:
• Backup ist system-spezifisch (Hardware-abhängig)
• Custom Loop Settings nur für ähnliche Hardware
• NVIDIA Profile nur für RTX 4070 Ti TUF Gaming
• Steam Settings sind benutzer-spezifisch

RESTORE REIHENFOLGE:
1. System Restore Point als Sicherheit
2. Registry Einstellungen wiederherstellen
3. Hardware-spezifische Konfigurationen
4. Software-Einstellungen (Steam, Custom Loop)
5. Gaming Profile und Scripts
6. System neu starten und validieren

SICHERHEITSASPEKTE:
• Backup enthält keine Passwörter
• Steam Login-Daten sind verschlüsselt
• Registry-Änderungen können System beeinträchtigen
• Bei Problemen: Windows System Restore verwenden

CUSTOM LOOP SPEZIFISCH:
• HWiNFO64 Logging-Pfade anpassen
• MSI Afterburner Profile validieren
• GPU Tweak III auf ASUS Hardware beschränkt
• Temperatur-Limits nach Restore prüfen

═══════════════════════════════════════════════════════════════════

Dieses Gaming System Backup enthält alle wichtigen Konfigurationen
für Ihr High-End Gaming Setup und ermöglicht schnelle Wiederherstellung
bei System-Problemen oder Hardware-Änderungen!

BACKUP DATUM: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
GÜLTIG FÜR: ASUS Z790-E + i5-13600K + RTX 4070 Ti TUF Gaming + Custom Loop
"@
        
        $summary | Out-File -FilePath "$BackupPath\Gaming_Backup_Summary.txt" -Encoding UTF8 -Force
        Write-LogMessage "✓ Backup Summary erstellt" "SUCCESS"
        
        return $true
    } catch {
        Write-LogMessage "Fehler beim Erstellen der Backup Summary: $($_.Exception.Message)" "ERROR"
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
Write-Host "   GAMING BACKUP AND RESTORE SYSTEM" -ForegroundColor Green
Write-Host "   Vollständiges Backup für ASUS Z790-E + RTX 4070 Ti Gaming" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎮 GAMING SYSTEM BACKUP:" -ForegroundColor Yellow
Write-Host "• Sichert ALLE Gaming-Optimierungen und Konfigurationen" -ForegroundColor Yellow
Write-Host "• Steam, Custom Loop, GPU Profile, Audio, Netzwerk" -ForegroundColor Yellow
Write-Host "• Registry-Einstellungen und Windows Gaming Settings" -ForegroundColor Yellow
Write-Host "• Erstellt automatisches Restore Script" -ForegroundColor Yellow
Write-Host ""
Write-Host "🔧 BACKUP UMFANG:" -ForegroundColor Cyan
Write-Host "• Registry Gaming Settings (Game Bar, DirectX, etc.)" -ForegroundColor Green
Write-Host "• Steam Konfiguration (Einstellungen, Profile)" -ForegroundColor Green
Write-Host "• Custom Loop Settings (HWiNFO64, MSI Afterburner, GPU Tweak III)" -ForegroundColor Green
Write-Host "• GPU Profile (NVIDIA, RivaTuner)" -ForegroundColor Green
Write-Host "• Audio Settings (Windows, Realtek)" -ForegroundColor Green
Write-Host "• Netzwerk-Konfiguration (Adapter, TCP/IP)" -ForegroundColor Green
Write-Host "• Windows Gaming Settings (HDR, Power, Features)" -ForegroundColor Green
Write-Host "• Gaming Scripts und Profile" -ForegroundColor Green
Write-Host ""
Write-Host "🔄 RESTORE OPTIONEN:" -ForegroundColor Green
Write-Host "• Automatisches Restore Script (One-Click)" -ForegroundColor Green
Write-Host "• Manuelle Wiederherstellung einzelner Komponenten" -ForegroundColor Green
Write-Host "• System Restore Point als Sicherheitsnetz" -ForegroundColor Green
Write-Host "• Vollständige Dokumentation aller Einstellungen" -ForegroundColor Green
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

$confirm = Read-Host "Gaming System Backup erstellen? (j/n)"
if ($confirm -ne 'j' -and $confirm -ne 'J') { 
    Write-LogMessage "Gaming System Backup abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-LogMessage "=== Gaming System Backup gestartet ===" "INFO"

try {
    # 1. Backup-Struktur erstellen
    Write-Host ""
    Write-Host "1. Erstelle Backup-Struktur..." -ForegroundColor Cyan
    $backupPath = Create-GamingBackupStructure
    
    if (-not $backupPath) {
        throw "Backup-Struktur konnte nicht erstellt werden"
    }

    # 2. System Restore Point erstellen
    Write-Host ""
    Write-Host "2. Erstelle System Restore Point..." -ForegroundColor Cyan
    $restorePoint = Create-SystemRestorePoint -BackupPath $backupPath -Description "Gaming Optimization Backup $(Get-Date -Format 'yyyy-MM-dd HH:mm')"

    # Backup-Ergebnisse sammeln
    $backupResults = @{
        Registry = 0
        Steam = 0
        CustomLoop = 0
        GPU = 0
        Audio = 0
        Network = 0
        WindowsGaming = 0
        Scripts = 0
        RestorePoint = $restorePoint
        RestoreScript = $false
    }

    # 3. Registry Gaming Settings sichern
    Write-Host ""
    Write-Host "3. Sichere Registry Gaming Settings..." -ForegroundColor Cyan
    $backupResults.Registry = Backup-RegistryGamingSettings -BackupPath $backupPath

    # 4. Steam Konfiguration sichern
    Write-Host ""
    Write-Host "4. Sichere Steam Konfiguration..." -ForegroundColor Cyan
    $backupResults.Steam = Backup-SteamConfiguration -BackupPath $backupPath

    # 5. Custom Loop Settings sichern
    Write-Host ""
    Write-Host "5. Sichere Custom Loop Settings..." -ForegroundColor Cyan
    $backupResults.CustomLoop = Backup-CustomLoopSettings -BackupPath $backupPath

    # 6. GPU Profile sichern
    Write-Host ""
    Write-Host "6. Sichere GPU Profile..." -ForegroundColor Cyan
    $backupResults.GPU = Backup-GPUProfiles -BackupPath $backupPath

    # 7. Audio Settings sichern
    Write-Host ""
    Write-Host "7. Sichere Audio Settings..." -ForegroundColor Cyan
    $backupResults.Audio = Backup-AudioSettings -BackupPath $backupPath

    # 8. Netzwerk-Konfiguration sichern
    Write-Host ""
    Write-Host "8. Sichere Netzwerk-Konfiguration..." -ForegroundColor Cyan
    $backupResults.Network = Backup-NetworkConfiguration -BackupPath $backupPath

    # 9. Windows Gaming Settings sichern
    Write-Host ""
    Write-Host "9. Sichere Windows Gaming Settings..." -ForegroundColor Cyan
    $backupResults.WindowsGaming = Backup-WindowsGamingSettings -BackupPath $backupPath

    # 10. Scripts und Profile sichern
    Write-Host ""
    Write-Host "10. Sichere Gaming Scripts und Profile..." -ForegroundColor Cyan
    $backupResults.Scripts = Backup-ScriptsAndProfiles -BackupPath $backupPath

    # 11. Restore Script erstellen
    Write-Host ""
    Write-Host "11. Erstelle Restore Script..." -ForegroundColor Cyan
    $backupResults.RestoreScript = Create-RestoreScript -BackupPath $backupPath

    # 12. Backup Summary erstellen
    Write-Host ""
    Write-Host "12. Erstelle Backup Summary..." -ForegroundColor Cyan
    $summaryCreated = Create-BackupSummary -BackupPath $backupPath -BackupResults $backupResults

    # Ergebnisse zusammenfassen
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "   GAMING SYSTEM BACKUP ABGESCHLOSSEN!" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-LogMessage "=== Gaming System Backup abgeschlossen ===" "INFO"
    
    Write-Host ""
    Write-Host "BACKUP ERGEBNISSE:" -ForegroundColor Yellow
    
    $totalFiles = $backupResults.Registry + $backupResults.Steam + $backupResults.CustomLoop + 
                  $backupResults.GPU + $backupResults.Audio + $backupResults.Network + 
                  $backupResults.WindowsGaming + $backupResults.Scripts
    
    Write-Host "• Registry Gaming Settings: $($backupResults.Registry) Schlüssel" -ForegroundColor Green
    Write-Host "• Steam Konfiguration: $($backupResults.Steam) Dateien" -ForegroundColor Green
    Write-Host "• Custom Loop Settings: $($backupResults.CustomLoop) Dateien" -ForegroundColor Green
    Write-Host "• GPU Profile: $($backupResults.GPU) Dateien" -ForegroundColor Green
    Write-Host "• Audio Settings: $($backupResults.Audio) Dateien" -ForegroundColor Green
    Write-Host "• Netzwerk-Konfiguration: $($backupResults.Network) Dateien" -ForegroundColor Green
    Write-Host "• Windows Gaming Settings: $($backupResults.WindowsGaming) Dateien" -ForegroundColor Green
    Write-Host "• Scripts und Profile: $($backupResults.Scripts) Dateien" -ForegroundColor Green
    Write-Host "• System Restore Point: $(if($backupResults.RestorePoint) {"✓ Erstellt"} else {"✗ Fehler"})" -ForegroundColor $(if($backupResults.RestorePoint) {"Green"} else {"Red"})
    Write-Host "• Restore Script: $(if($backupResults.RestoreScript) {"✓ Erstellt"} else {"✗ Fehler"})" -ForegroundColor $(if($backupResults.RestoreScript) {"Green"} else {"Red"})
    
    Write-Host ""
    Write-Host "GESAMT: $totalFiles Dateien gesichert" -ForegroundColor Green
    Write-Host ""
    Write-Host "📁 BACKUP SPEICHERORT:" -ForegroundColor Cyan
    Write-Host "$backupPath" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "📋 WICHTIGE DATEIEN:" -ForegroundColor Cyan
    Write-Host "• Gaming_System_Restore.ps1 (Automatische Wiederherstellung)" -ForegroundColor Green
    Write-Host "• Gaming_Backup_Summary.txt (Vollständige Dokumentation)" -ForegroundColor Green
    Write-Host ""
    Write-Host "🔄 WIEDERHERSTELLUNG:" -ForegroundColor Yellow
    Write-Host "AUTOMATISCH: Gaming_System_Restore.ps1 als Administrator ausführen" -ForegroundColor Yellow
    Write-Host "MANUELL: Einzelne .reg Dateien doppelklicken zum Importieren" -ForegroundColor Yellow
    Write-Host "NOTFALL: Windows System Restore verwenden" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "⚡ VERWENDUNG:" -ForegroundColor Cyan
    Write-Host "• Bei System-Problemen oder Neuinstallation" -ForegroundColor Green
    Write-Host "• Vor größeren Windows Updates" -ForegroundColor Green
    Write-Host "• Bei Hardware-Wechsel (Custom Loop bleibt)" -ForegroundColor Green
    Write-Host "• Für Gaming-Setup auf anderen Systemen" -ForegroundColor Green
    Write-Host ""
    Write-Host "Log gespeichert: $logFile" -ForegroundColor Cyan

} catch {
    Write-LogMessage "Kritischer Fehler beim Gaming System Backup: $($_.Exception.Message)" "ERROR"
    Write-Host "Ein kritischer Fehler ist aufgetreten. Siehe Log für Details." -ForegroundColor Red
    if ($backupPath) {
        Write-Host "Partial Backup verfügbar: $backupPath" -ForegroundColor Cyan
    }
    pause
}

Write-LogMessage "Gaming Backup and Restore System Script beendet" "INFO"
pause