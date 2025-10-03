# =====================================================================
# NETWORK GAMING & STREAMING OPTIMIZATION SCRIPT
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Setup
# Version: 2.0 - September 2025 Optimiert
# Als Administrator ausführen!
# =====================================================================

# Error Handling und Logging Setup
$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\Network_Optimization_Log_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').txt"

function Write-LogMessage {
    param([string]$Message, [string]$Type = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Type] $Message"
    Write-Host $logEntry -ForegroundColor $(if($Type -eq "ERROR") {"Red"} elseif($Type -eq "WARNING") {"Yellow"} else {"Green"})
    Add-Content -Path $logFile -Value $logEntry
}

function Test-AdminRights {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Admin-Check
if (-not (Test-AdminRights)) {
    Write-Host "FEHLER: Dieses Script muss als Administrator ausgeführt werden!" -ForegroundColor Red
    Write-Host "Rechtsklick auf PowerShell -> 'Als Administrator ausführen'" -ForegroundColor Yellow
    pause
    exit 1
}

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   NETWORK GAMING & STREAMING OPTIMIZATION" -ForegroundColor Green
Write-Host "   Optimiert für 1Gbit LAN + 50Mbit Upload" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Dieses Script optimiert Netzwerkeinstellungen für:" -ForegroundColor Yellow
Write-Host "• Gaming (niedrige Latenz)" -ForegroundColor Yellow
Write-Host "• Streaming (stabile Upload-Performance)" -ForegroundColor Yellow
Write-Host "• QoS für Gaming-Traffic" -ForegroundColor Yellow
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
Write-Host ""

$confirm = Read-Host "Fortfahren? (j/n)"
if ($confirm -ne 'j' -and $confirm -ne 'J') { 
    Write-LogMessage "Abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-LogMessage "=== Network Gaming Optimization gestartet ===" "INFO"

try {
    # 1. Netzwerkadapter ermitteln
    Write-Host "1. Ermittle aktive Netzwerkadapter..." -ForegroundColor Cyan
    Write-LogMessage "Ermittle Netzwerkadapter" "INFO"
    
    $activeAdapters = Get-NetAdapter | Where-Object {$_.Status -eq "Up"}
    $ethernetAdapter = $activeAdapters | Where-Object {$_.PhysicalMediaType -eq "802.3" -or $_.Name -like "*Ethernet*"}
    $wifiAdapter = $activeAdapters | Where-Object {$_.PhysicalMediaType -eq "Native 802.11" -or $_.Name -like "*Wi-Fi*" -or $_.Name -like "*WiFi*"}
    
    Write-LogMessage "Gefundene Adapter:" "INFO"
    foreach ($adapter in $activeAdapters) {
        Write-LogMessage "  - $($adapter.Name) ($($adapter.PhysicalMediaType)) - Status: $($adapter.Status)" "INFO"
    }
    
    if (-not $ethernetAdapter -and -not $wifiAdapter) {
        Write-LogMessage "Keine aktiven Netzwerkadapter gefunden!" "ERROR"
        pause
        exit 1
    }

    # 2. TCP/IP Stack optimieren
    Write-Host "2. Optimiere TCP/IP Stack..." -ForegroundColor Cyan
    Write-LogMessage "Optimiere TCP/IP Stack" "INFO"
    try {
        netsh int tcp set global autotuninglevel=normal | Out-Null
        netsh int tcp set global rss=enabled | Out-Null
        netsh int tcp set global netdma=enabled | Out-Null
        netsh int tcp set global dca=enabled | Out-Null
        netsh int tcp set global ecncapability=enabled | Out-Null
        netsh int tcp set global timestamps=disabled | Out-Null
        netsh int tcp set global initialRto=2000 | Out-Null
        netsh int tcp set global rsc=enabled | Out-Null
        netsh int tcp set global nonsackrttresiliency=disabled | Out-Null
        netsh int tcp set global chimney=enabled | Out-Null
        
        Write-LogMessage "TCP/IP Stack optimiert" "INFO"
    } catch {
        Write-LogMessage "Fehler bei TCP/IP Optimierung: $($_.Exception.Message)" "ERROR"
    }

    # 3. Ethernet Adapter optimieren (falls vorhanden)
    if ($ethernetAdapter) {
        Write-Host "3. Optimiere Ethernet Adapter: $($ethernetAdapter.Name)..." -ForegroundColor Cyan
        Write-LogMessage "Optimiere Ethernet Adapter: $($ethernetAdapter.Name)" "INFO"
        
        try {
            $adapterSettings = @{
                "Interrupt Moderation" = "Disabled"
                "Interrupt Moderation Rate" = "Off"
                "Receive Side Scaling" = "Enabled"
                "Large Send Offload V2 (IPv4)" = "Enabled"
                "Large Send Offload V2 (IPv6)" = "Enabled"
                "TCP Checksum Offload (IPv4)" = "Enabled"
                "TCP Checksum Offload (IPv6)" = "Enabled"
                "UDP Checksum Offload (IPv4)" = "Enabled"
                "UDP Checksum Offload (IPv6)" = "Enabled"
                "Receive Buffers" = "2048"
                "Transmit Buffers" = "2048"
                "Flow Control" = "Disabled"
                "Energy Efficient Ethernet" = "Disabled"
                "Green Ethernet" = "Disabled"
                "Advanced EEE" = "Disabled"
                "Speed & Duplex" = "1.0 Gbps Full Duplex"
                "Jumbo Packet" = "Disabled"
            }
            
            foreach ($setting in $adapterSettings.GetEnumerator()) {
                try {
                    Set-NetAdapterAdvancedProperty -Name $ethernetAdapter.Name -DisplayName $setting.Key -DisplayValue $setting.Value -ErrorAction SilentlyContinue
                    Write-LogMessage "  - $($setting.Key): $($setting.Value)" "INFO"
                } catch {
                    Write-LogMessage "  - $($setting.Key): Nicht verfügbar oder Fehler" "WARNING"
                }
            }
            
            Write-LogMessage "Ethernet Adapter optimiert" "INFO"
        } catch {
            Write-LogMessage "Fehler bei Ethernet Optimierung: $($_.Exception.Message)" "ERROR"
        }
    }

    # 4. DNS optimieren (Gaming-optimierte Server)
    Write-Host "4. Setze Gaming-optimierte DNS Server..." -ForegroundColor Cyan
    Write-LogMessage "Setze DNS Server" "INFO"
    
    $primaryDNS = "1.1.1.1"    # Cloudflare - niedrigste Latenz
    $secondaryDNS = "1.0.0.1"  # Cloudflare Secondary
    $tertiaryDNS = "9.9.9.9"   # Quad9 - Sicherheit
    
    try {
        foreach ($adapter in $activeAdapters) {
            Set-DnsClientServerAddress -InterfaceAlias $adapter.Name -ServerAddresses $primaryDNS, $secondaryDNS, $tertiaryDNS -ErrorAction SilentlyContinue
            Write-LogMessage "DNS für $($adapter.Name) gesetzt: $primaryDNS, $secondaryDNS, $tertiaryDNS" "INFO"
        }
        
        Clear-DnsClientCache
        Set-DnsClientGlobalSetting -SuffixSearchList @() -ErrorAction SilentlyContinue
        Write-LogMessage "DNS Cache geleert und optimiert" "INFO"
    } catch {
        Write-LogMessage "Fehler bei DNS Konfiguration: $($_.Exception.Message)" "ERROR"
    }

    # 5. QoS für Gaming Traffic konfigurieren
    Write-Host "5. Konfiguriere Gaming QoS..." -ForegroundColor Cyan
    Write-LogMessage "Konfiguriere QoS Policies" "INFO"
    
    try {
        Get-NetQosPolicy | Remove-NetQosPolicy -Confirm:$false -ErrorAction SilentlyContinue
        
        # Gaming Traffic (höchste Priorität)
        New-NetQosPolicy -Name "Gaming_High_Priority" -AppPathNameMatchCondition "*game*.exe" -PriorityValue 7 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "Steam_Gaming" -AppPathNameMatchCondition "*steam*.exe" -PriorityValue 6 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "Epic_Games" -AppPathNameMatchCondition "*EpicGamesLauncher*.exe" -PriorityValue 6 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "Warzone" -AppPathNameMatchCondition "*ModernWarfare*.exe" -PriorityValue 7 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "Satisfactory" -AppPathNameMatchCondition "*Satisfactory*.exe" -PriorityValue 6 -ErrorAction SilentlyContinue | Out-Null
        
        # Streaming (mittlere Priorität mit Bandbreitenbegrenzung für 50Mbit Upload)
        New-NetQosPolicy -Name "OBS_Streaming" -AppPathNameMatchCondition "*obs64*.exe" -ThrottleRateActionBitsPerSecond 8MB -PriorityValue 5 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "StreamLabs_OBS" -AppPathNameMatchCondition "*Streamlabs*.exe" -ThrottleRateActionBitsPerSecond 8MB -PriorityValue 5 -ErrorAction SilentlyContinue | Out-Null
        
        # Communication Apps (niedrige Priorität)
        New-NetQosPolicy -Name "Discord_Limited" -AppPathNameMatchCondition "*Discord*.exe" -ThrottleRateActionBitsPerSecond 2MB -PriorityValue 3 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "TeamSpeak_Limited" -AppPathNameMatchCondition "*TeamSpeak*.exe" -ThrottleRateActionBitsPerSecond 1MB -PriorityValue 3 -ErrorAction SilentlyContinue | Out-Null
        
        # Browser (niedrigste Priorität)
        New-NetQosPolicy -Name "Browser_Low" -AppPathNameMatchCondition "*chrome*.exe" -PriorityValue 2 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "Firefox_Low" -AppPathNameMatchCondition "*firefox*.exe" -PriorityValue 2 -ErrorAction SilentlyContinue | Out-Null
        New-NetQosPolicy -Name "Edge_Low" -AppPathNameMatchCondition "*msedge*.exe" -PriorityValue 2 -ErrorAction SilentlyContinue | Out-Null
        
        Write-LogMessage "QoS Policies erstellt" "INFO"
    } catch {
        Write-LogMessage "Fehler bei QoS Konfiguration: $($_.Exception.Message)" "ERROR"
    }

    # 6. Windows Firewall für Gaming optimieren
    Write-Host "6. Optimiere Windows Firewall..." -ForegroundColor Cyan
    Write-LogMessage "Optimiere Firewall Settings" "INFO"
    
    try {
        $gamingPorts = @(
            @{Name="Twitch_RTMP"; Port=1935; Protocol="TCP"}
            @{Name="OBS_RTMP"; Port=1935; Protocol="TCP"} 
            @{Name="Steam_Gaming"; Port="27000-27050"; Protocol="UDP"}
            @{Name="Epic_Games"; Port="5222,7777,7778,7780"; Protocol="TCP"}
            @{Name="Discord_Voice"; Port="50000-65535"; Protocol="UDP"}
            @{Name="TeamSpeak"; Port="9987"; Protocol="UDP"}
            @{Name="YouTube_RTMP"; Port="1935,80,443"; Protocol="TCP"}
        )
        
        foreach ($port in $gamingPorts) {
            try {
                if ($port.Port -like "*-*") {
                    $startPort, $endPort = $port.Port -split "-"
                    New-NetFirewallRule -DisplayName "$($port.Name)_Outbound" -Direction Outbound -Protocol $port.Protocol -LocalPort $startPort-$endPort -Action Allow -ErrorAction SilentlyContinue | Out-Null
                } elseif ($port.Port -like "*,*") {
                    $ports = $port.Port -split ","
                    foreach ($singlePort in $ports) {
                        New-NetFirewallRule -DisplayName "$($port.Name)_$singlePort" -Direction Outbound -Protocol $port.Protocol -LocalPort $singlePort -Action Allow -ErrorAction SilentlyContinue | Out-Null
                    }
                } else {
                    New-NetFirewallRule -DisplayName "$($port.Name)_Outbound" -Direction Outbound -Protocol $port.Protocol -LocalPort $port.Port -Action Allow -ErrorAction SilentlyContinue | Out-Null
                }
                Write-LogMessage "  - Firewall Regel erstellt: $($port.Name)" "INFO"
            } catch {
                Write-LogMessage "  - Fehler bei Firewall Regel: $($port.Name)" "WARNING"
            }
        }
    } catch {
        Write-LogMessage "Fehler bei Firewall Optimierung: $($_.Exception.Message)" "ERROR"
    }

    # 7. Network Adapter Buffer Sizes optimieren
    Write-Host "7. Optimiere Buffer Sizes..." -ForegroundColor Cyan
    Write-LogMessage "Optimiere Netzwerk Buffer" "INFO"
    
    try {
        $networkRegPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
        
        New-ItemProperty -Path $networkRegPath -Name "TcpWindowSize" -Value 65536 -PropertyType DWORD -Force | Out-Null
        New-ItemProperty -Path $networkRegPath -Name "TcpTimedWaitDelay" -Value 30 -PropertyType DWORD -Force | Out-Null
        New-ItemProperty -Path $networkRegPath -Name "DefaultTTL" -Value 64 -PropertyType DWORD -Force | Out-Null
        New-ItemProperty -Path $networkRegPath -Name "EnablePMTUBHDetect" -Value 0 -PropertyType DWORD -Force | Out-Null
        New-ItemProperty -Path $networkRegPath -Name "EnablePMTUDiscovery" -Value 1 -PropertyType DWORD -Force | Out-Null
        New-ItemProperty -Path $networkRegPath -Name "GlobalMaxTcpWindowSize" -Value 65536 -PropertyType DWORD -Force | Out-Null
        
        Write-LogMessage "TCP Buffer Settings optimiert" "INFO"
    } catch {
        Write-LogMessage "Fehler bei Buffer Optimierung: $($_.Exception.Message)" "ERROR"
    }

    # 8. Gaming-spezifische Registry Optimierungen
    Write-Host "8. Anwenden Gaming-spezifischer Optimierungen..." -ForegroundColor Cyan
    Write-LogMessage "Anwenden Gaming Registry Settings" "INFO"
    
    try {
        # NVIDIA Network Settings optimieren
        $nvidiaNetworkPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}"
        if (Test-Path $nvidiaNetworkPath) {
            $subKeys = Get-ChildItem $nvidiaNetworkPath | Where-Object { $_.PSChildName -match "^\d{4}$" }
            foreach ($subKey in $subKeys) {
                $driverDesc = Get-ItemProperty -Path $subKey.PSPath -Name "DriverDesc" -ErrorAction SilentlyContinue
                if ($driverDesc -and $driverDesc.DriverDesc -like "*NVIDIA*") {
                    New-ItemProperty -Path $subKey.PSPath -Name "*InterruptModeration" -Value "0" -PropertyType String -Force -ErrorAction SilentlyContinue | Out-Null
                    New-ItemProperty -Path $subKey.PSPath -Name "*RSS" -Value "1" -PropertyType String -Force -ErrorAction SilentlyContinue | Out-Null
                    Write-LogMessage "NVIDIA Netzwerk-Adapter optimiert" "INFO"
                }
            }
        }
        
        # MMTimer Resolution für bessere Netzwerk Performance
        $mmtimerPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel"
        if (-not (Test-Path $mmtimerPath)) {
            New-Item -Path $mmtimerPath -Force | Out-Null
        }
        New-ItemProperty -Path $mmtimerPath -Name "GlobalTimerResolutionRequests" -Value 1 -PropertyType DWORD -Force -ErrorAction SilentlyContinue | Out-Null
        
        Write-LogMessage "Gaming Registry Settings angewendet" "INFO"
    } catch {
        Write-LogMessage "Fehler bei Registry Optimierung: $($_.Exception.Message)" "ERROR"
    }

    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "   NETZWERK OPTIMIERUNG ABGESCHLOSSEN!" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-LogMessage "=== Network Gaming Optimization abgeschlossen ===" "INFO"
    
    Write-Host ""
    Write-Host "ANGEWENDETE OPTIMIERUNGEN:" -ForegroundColor Yellow
    Write-Host "• TCP/IP Stack für Gaming optimiert" -ForegroundColor Green
    Write-Host "• Netzwerkadapter advanced properties konfiguriert" -ForegroundColor Green
    Write-Host "• Gaming-optimierte DNS Server (Cloudflare)" -ForegroundColor Green
    Write-Host "• QoS Policies für Gaming/Streaming Traffic" -ForegroundColor Green
    Write-Host "• Windows Firewall Gaming-Ports freigeschaltet" -ForegroundColor Green
    Write-Host "• Buffer Sizes für niedrige Latenz optimiert" -ForegroundColor Green
    Write-Host ""
    Write-Host "EMPFOHLENE NÄCHSTE SCHRITTE:" -ForegroundColor Cyan
    Write-Host "• Testen Sie die Latenz mit 'ping 8.8.8.8'" -ForegroundColor Yellow
    Write-Host "• Führen Sie einen Speedtest durch" -ForegroundColor Yellow
    Write-Host "• Starten Sie ein Spiel zum Testen der Performance" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Log gespeichert: $logFile" -ForegroundColor Cyan

} catch {
    Write-LogMessage "Kritischer Fehler: $($_.Exception.Message)" "ERROR"
    Write-Host "Ein kritischer Fehler ist aufgetreten. Siehe Log für Details." -ForegroundColor Red
    pause
}

Write-LogMessage "Script beendet" "INFO"
pause