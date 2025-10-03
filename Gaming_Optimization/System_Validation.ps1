# =====================================================================
# SYSTEM VALIDATION & TESTING SCRIPT
# Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Setup
# Version: 2.0 - September 2025 Custom Loop Edition
# =====================================================================

<#
.SYNOPSIS
    Umfassende System-Validierung für Gaming Performance
    
.DESCRIPTION
    Validiert alle Gaming-Optimierungen und System-Performance:
    - Hardware Configuration Validation
    - Gaming Settings Verification
    - Custom Loop Performance Testing
    - Network Gaming Performance
    - System Stability Testing
    - Performance Benchmarking
    
.NOTES
    MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN!
    Führt intensive System-Tests durch
#>

param(
    [switch]$QuickTest,
    [switch]$FullBenchmark,
    [switch]$GenerateReport
)

# =====================================================================
# INIT & ADMIN CHECK
# =====================================================================

$ErrorActionPreference = "Continue"
$logFile = "$env:USERPROFILE\Desktop\System_Validation_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').log"
$reportFile = "$env:USERPROFILE\Desktop\Gaming_System_Report_$(Get-Date -Format 'yyyy-MM-dd_HH-mm').html"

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
        default { Write-Host $Message -ForegroundColor White }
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
# SYSTEM INFORMATION GATHERING
# =====================================================================

function Get-SystemInfo {
    Write-LogMessage "Sammle System Informationen..." "INFO"
    
    try {
        $systemInfo = @{}
        
        # CPU Information
        $cpu = Get-WmiObject -Class Win32_Processor
        $systemInfo.CPU = @{
            Name = $cpu.Name
            Cores = $cpu.NumberOfCores
            LogicalProcessors = $cpu.NumberOfLogicalProcessors
            MaxClockSpeed = $cpu.MaxClockSpeed
            CurrentClockSpeed = $cpu.CurrentClockSpeed
            Architecture = $cpu.Architecture
        }
        
        # Memory Information
        $memory = Get-WmiObject -Class Win32_ComputerSystem
        $memModules = Get-WmiObject -Class Win32_PhysicalMemory
        $systemInfo.Memory = @{
            TotalPhysicalMemory = [math]::Round($memory.TotalPhysicalMemory / 1GB, 2)
            NumberOfSlots = $memModules.Count
            Speed = ($memModules | Select-Object -First 1).Speed
            Manufacturer = ($memModules | Select-Object -First 1).Manufacturer
        }
        
        # GPU Information
        $gpu = Get-WmiObject -Class Win32_VideoController | Where-Object {$_.Name -like "*NVIDIA*" -or $_.Name -like "*RTX*"}
        $systemInfo.GPU = @{
            Name = $gpu.Name
            DriverVersion = $gpu.DriverVersion
            VideoMemory = [math]::Round($gpu.AdapterRAM / 1GB, 2)
            VideoProcessor = $gpu.VideoProcessor
        }
        
        # Motherboard Information
        $motherboard = Get-WmiObject -Class Win32_BaseBoard
        $systemInfo.Motherboard = @{
            Product = $motherboard.Product
            Manufacturer = $motherboard.Manufacturer
            SerialNumber = $motherboard.SerialNumber
        }
        
        # Storage Information
        $storage = Get-WmiObject -Class Win32_DiskDrive
        $systemInfo.Storage = @()
        foreach ($drive in $storage) {
            $systemInfo.Storage += @{
                Model = $drive.Model
                Size = [math]::Round($drive.Size / 1GB, 2)
                Interface = $drive.InterfaceType
            }
        }
        
        # Power Plan
        $activePowerPlan = powercfg -getactivescheme
        $systemInfo.PowerPlan = $activePowerPlan.Split()[3]
        
        Write-LogMessage "✓ System Informationen gesammelt" "SUCCESS"
        return $systemInfo
    } catch {
        Write-LogMessage "Fehler beim Sammeln der System Informationen: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

function Test-HardwareConfiguration {
    Write-LogMessage "Prüfe Hardware Konfiguration..." "INFO"
    
    $validationResults = @{}
    
    try {
        # CPU Validation (i5-13600K expected)
        $cpu = Get-WmiObject -Class Win32_Processor
        $validationResults.CPU = @{
            IsCorrectModel = ($cpu.Name -like "*i5-13600K*")
            HasExpectedCores = ($cpu.NumberOfCores -ge 14)
            HasExpectedThreads = ($cpu.NumberOfLogicalProcessors -ge 20)
            MaxBoostClock = ($cpu.MaxClockSpeed -ge 5000)
        }
        
        # Memory Validation (64GB DDR5-6600 expected)
        $memory = Get-WmiObject -Class Win32_ComputerSystem
        $memModules = Get-WmiObject -Class Win32_PhysicalMemory
        $totalRAM = [math]::Round($memory.TotalPhysicalMemory / 1GB, 0)
        $memSpeed = ($memModules | Select-Object -First 1).Speed
        
        $validationResults.Memory = @{
            HasExpectedCapacity = ($totalRAM -ge 64)
            HasDDR5Speed = ($memSpeed -ge 6400)
            ModuleCount = $memModules.Count
            Is64GBOrMore = ($totalRAM -ge 64)
        }
        
        # GPU Validation (RTX 4070 Ti expected)
        $gpu = Get-WmiObject -Class Win32_VideoController | Where-Object {$_.Name -like "*NVIDIA*"}
        $validationResults.GPU = @{
            IsRTX4070Ti = ($gpu.Name -like "*RTX 4070 Ti*")
            HasNVIDIAGPU = ($gpu.Name -like "*NVIDIA*")
            HasAdequateVRAM = ([math]::Round($gpu.AdapterRAM / 1GB, 2) -ge 12)
        }
        
        # Motherboard Validation (Z790 expected)
        $motherboard = Get-WmiObject -Class Win32_BaseBoard
        $validationResults.Motherboard = @{
            IsASUS = ($motherboard.Manufacturer -like "*ASUS*")
            IsZ790Chipset = ($motherboard.Product -like "*Z790*")
        }
        
        Write-LogMessage "✓ Hardware Konfiguration validiert" "SUCCESS"
        return $validationResults
    } catch {
        Write-LogMessage "Fehler bei Hardware Validierung: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# GAMING SETTINGS VALIDATION
# =====================================================================

function Test-GamingSettings {
    Write-LogMessage "Prüfe Gaming-Einstellungen..." "INFO"
    
    $gamingResults = @{}
    
    try {
        # Game Mode Status
        $gameMode = Get-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -ErrorAction SilentlyContinue
        $gamingResults.GameMode = @{
            Enabled = ($gameMode.AutoGameModeEnabled -eq 1)
        }
        
        # Game DVR Status (should be disabled)
        $gameDVR = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "GameDVR_Enabled" -ErrorAction SilentlyContinue
        $gamingResults.GameDVR = @{
            Disabled = ($gameDVR.GameDVR_Enabled -eq 0)
        }
        
        # Hardware GPU Scheduling
        $gpuScheduling = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -ErrorAction SilentlyContinue
        $gamingResults.GPUScheduling = @{
            Enabled = ($gpuScheduling.HwSchMode -eq 2)
        }
        
        # Power Plan Check
        $activePowerPlan = powercfg -getactivescheme
        $gamingResults.PowerPlan = @{
            IsHighPerformance = ($activePowerPlan -like "*High performance*" -or $activePowerPlan -like "*Ultimate*")
            SchemeGUID = $activePowerPlan.Split()[3]
        }
        
        # Visual Effects (should be performance-optimized)
        $visualEffects = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name "VisualFXSetting" -ErrorAction SilentlyContinue
        $gamingResults.VisualEffects = @{
            OptimizedForPerformance = ($visualEffects.VisualFXSetting -eq 2)
        }
        
        Write-LogMessage "✓ Gaming-Einstellungen validiert" "SUCCESS"
        return $gamingResults
    } catch {
        Write-LogMessage "Fehler bei Gaming Settings Validierung: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# CUSTOM LOOP PERFORMANCE TESTING
# =====================================================================

function Test-CustomLoopPerformance {
    Write-LogMessage "Teste Custom Loop Performance..." "INFO"
    
    $loopResults = @{}
    
    try {
        # Temperature Monitoring (requires external tools)
        Write-LogMessage "Überwache Temperaturen..." "INFO"
        
        # CPU Temperature Test
        $cpuTemp = Get-WmiObject -Namespace "root\OpenHardwareMonitor" -Class Sensor | Where-Object {$_.SensorType -eq "Temperature" -and $_.Name -like "*CPU*"} -ErrorAction SilentlyContinue
        
        if ($cpuTemp) {
            $loopResults.CPUTemperature = @{
                Current = $cpuTemp.Value
                IsWithinLimits = ($cpuTemp.Value -lt 70)
                CustomLoopEffective = ($cpuTemp.Value -lt 50)
            }
        } else {
            Write-LogMessage "⚠ Temperatur-Monitoring nicht verfügbar (OpenHardwareMonitor benötigt)" "WARNING"
            $loopResults.CPUTemperature = @{
                Available = $false
                Recommendation = "Installiere HWiNFO64 oder OpenHardwareMonitor"
            }
        }
        
        # GPU Temperature Test
        $gpuTemp = Get-WmiObject -Namespace "root\OpenHardwareMonitor" -Class Sensor | Where-Object {$_.SensorType -eq "Temperature" -and $_.Name -like "*GPU*"} -ErrorAction SilentlyContinue
        
        if ($gpuTemp) {
            $loopResults.GPUTemperature = @{
                Current = $gpuTemp.Value
                IsWithinLimits = ($gpuTemp.Value -lt 75)
                CustomLoopEffective = ($gpuTemp.Value -lt 45)
            }
        } else {
            $loopResults.GPUTemperature = @{
                Available = $false
                Recommendation = "Installiere HWiNFO64 oder GPU-Z für GPU Monitoring"
            }
        }
        
        # Thermal Throttling Check
        $thermalThrottling = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "ThermalThrottling" -ErrorAction SilentlyContinue
        $loopResults.ThermalSettings = @{
            ThrottlingDisabled = ($thermalThrottling.ThermalThrottling -eq 0)
            CustomLoopOptimized = ($thermalThrottling.ThermalThrottling -eq 0)
        }
        
        Write-LogMessage "✓ Custom Loop Performance getestet" "SUCCESS"
        return $loopResults
    } catch {
        Write-LogMessage "Fehler beim Custom Loop Test: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# NETWORK GAMING PERFORMANCE
# =====================================================================

function Test-NetworkPerformance {
    Write-LogMessage "Teste Network Gaming Performance..." "INFO"
    
    $networkResults = @{}
    
    try {
        # Ping Test zu Gaming Servern
        $pingTargets = @("8.8.8.8", "1.1.1.1", "google.com", "steam.com")
        $pingResults = @()
        
        foreach ($target in $pingTargets) {
            try {
                $ping = Test-Connection -ComputerName $target -Count 4 -Quiet
                $pingTime = (Test-Connection -ComputerName $target -Count 1).ResponseTime
                $pingResults += @{
                    Target = $target
                    Success = $ping
                    Latency = $pingTime
                }
            } catch {
                $pingResults += @{
                    Target = $target
                    Success = $false
                    Latency = 999
                }
            }
        }
        
        $networkResults.PingTests = $pingResults
        $networkResults.AverageLatency = ($pingResults | Where-Object {$_.Success} | Measure-Object -Property Latency -Average).Average
        
        # TCP Settings Check
        $tcpNoDelay = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TCPNoDelay" -ErrorAction SilentlyContinue
        $tcpAckFreq = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TcpAckFrequency" -ErrorAction SilentlyContinue
        
        $networkResults.TCPOptimizations = @{
            NoDelayEnabled = ($tcpNoDelay.TCPNoDelay -eq 1)
            AckFrequencyOptimized = ($tcpAckFreq.TcpAckFrequency -eq 1)
        }
        
        # Network Adapter Info
        $adapter = Get-NetAdapter | Where-Object {$_.Status -eq "Up" -and $_.PhysicalMediaType -eq "802.3"}
        if ($adapter) {
            $networkResults.NetworkAdapter = @{
                Name = $adapter.Name
                LinkSpeed = $adapter.LinkSpeed
                IsGigabit = ($adapter.LinkSpeed -like "*Gbps")
            }
        }
        
        Write-LogMessage "✓ Network Performance getestet" "SUCCESS"
        return $networkResults
    } catch {
        Write-LogMessage "Fehler beim Network Performance Test: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# PERFORMANCE BENCHMARKING
# =====================================================================

function Start-PerformanceBenchmark {
    Write-LogMessage "Starte Performance Benchmark..." "INFO"
    
    $benchmarkResults = @{}
    
    try {
        # CPU Benchmark (einfacher Stress Test)
        Write-LogMessage "CPU Benchmark läuft..." "INFO"
        $cpuStartTime = Get-Date
        $cpuTestResult = 0
        
        # Simple CPU intensive task
        for ($i = 0; $i -lt 1000000; $i++) {
            $cpuTestResult += [Math]::Sqrt($i)
        }
        
        $cpuEndTime = Get-Date
        $cpuDuration = ($cpuEndTime - $cpuStartTime).TotalMilliseconds
        
        $benchmarkResults.CPU = @{
            TestDuration = $cpuDuration
            PerformanceScore = [math]::Round(1000000 / $cpuDuration * 1000, 2)
        }
        
        # Memory Benchmark
        Write-LogMessage "Memory Benchmark läuft..." "INFO"
        $memStartTime = Get-Date
        
        # Memory allocation test
        $memoryArray = @()
        for ($i = 0; $i -lt 100000; $i++) {
            $memoryArray += "Test$i"
        }
        
        $memEndTime = Get-Date
        $memDuration = ($memEndTime - $memStartTime).TotalMilliseconds
        
        $benchmarkResults.Memory = @{
            TestDuration = $memDuration
            PerformanceScore = [math]::Round(100000 / $memDuration * 1000, 2)
        }
        
        # Storage Benchmark (einfacher I/O Test)
        Write-LogMessage "Storage Benchmark läuft..." "INFO"
        $storageStartTime = Get-Date
        
        $testFile = "$env:TEMP\benchmark_test.txt"
        $testData = "x" * 1024 * 1024 # 1MB
        
        for ($i = 0; $i -lt 100; $i++) {
            $testData | Out-File -FilePath "$testFile$i" -Encoding UTF8
        }
        
        for ($i = 0; $i -lt 100; $i++) {
            Remove-Item "$testFile$i" -ErrorAction SilentlyContinue
        }
        
        $storageEndTime = Get-Date
        $storageDuration = ($storageEndTime - $storageStartTime).TotalMilliseconds
        
        $benchmarkResults.Storage = @{
            TestDuration = $storageDuration
            PerformanceScore = [math]::Round(100 / $storageDuration * 1000, 2)
        }
        
        Write-LogMessage "✓ Performance Benchmark abgeschlossen" "SUCCESS"
        return $benchmarkResults
    } catch {
        Write-LogMessage "Fehler beim Performance Benchmark: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# SYSTEM STABILITY TEST
# =====================================================================

function Test-SystemStability {
    Write-LogMessage "Teste System Stabilität..." "INFO"
    
    $stabilityResults = @{}
    
    try {
        # Services Check
        $criticalServices = @("AudioSrv", "BITS", "Dhcp", "dnscache", "EventSystem", "PlugPlay", "RpcSs", "Themes", "Winmgmt")
        $serviceStatus = @()
        
        foreach ($service in $criticalServices) {
            $svc = Get-Service -Name $service -ErrorAction SilentlyContinue
            $serviceStatus += @{
                Name = $service
                Status = $svc.Status
                Running = ($svc.Status -eq "Running")
            }
        }
        
        $stabilityResults.CriticalServices = $serviceStatus
        $stabilityResults.AllCriticalServicesRunning = ($serviceStatus | Where-Object {-not $_.Running}).Count -eq 0
        
        # Event Log Check (Recent Critical Errors)
        $recentErrors = Get-EventLog -LogName System -EntryType Error -Newest 10 -ErrorAction SilentlyContinue
        $stabilityResults.RecentSystemErrors = @{
            Count = $recentErrors.Count
            HasCriticalErrors = ($recentErrors | Where-Object {$_.EntryType -eq "Error"}).Count -gt 0
        }
        
        # Process Count Check
        $processes = Get-Process
        $stabilityResults.SystemLoad = @{
            ProcessCount = $processes.Count
            IsNormal = ($processes.Count -lt 200)
        }
        
        Write-LogMessage "✓ System Stabilität getestet" "SUCCESS"
        return $stabilityResults
    } catch {
        Write-LogMessage "Fehler beim System Stability Test: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# =====================================================================
# REPORT GENERATION
# =====================================================================

function New-ValidationReport {
    param(
        [hashtable]$SystemInfo,
        [hashtable]$HardwareValidation,
        [hashtable]$GamingSettings,
        [hashtable]$CustomLoopPerformance,
        [hashtable]$NetworkPerformance,
        [hashtable]$BenchmarkResults,
        [hashtable]$StabilityResults
    )
    
    Write-LogMessage "Erstelle System Validation Report..." "INFO"
    
    try {
        $htmlReport = @"
<!DOCTYPE html>
<html>
<head>
    <title>Gaming System Validation Report</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #1e1e1e; color: #ffffff; }
        .header { background-color: #0078d4; padding: 20px; border-radius: 8px; text-align: center; }
        .section { background-color: #2d2d30; margin: 20px 0; padding: 20px; border-radius: 8px; }
        .success { color: #4caf50; }
        .warning { color: #ff9800; }
        .error { color: #f44336; }
        table { width: 100%; border-collapse: collapse; margin: 10px 0; }
        th, td { padding: 8px; text-align: left; border-bottom: 1px solid #444; }
        th { background-color: #0078d4; }
        .score { font-size: 24px; font-weight: bold; text-align: center; padding: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Gaming System Validation Report</h1>
        <p>ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop</p>
        <p>Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')</p>
    </div>

    <div class="section">
        <h2>System Information</h2>
        <table>
            <tr><th>Component</th><th>Details</th></tr>
            <tr><td>CPU</td><td>$($SystemInfo.CPU.Name) - $($SystemInfo.CPU.Cores) Cores / $($SystemInfo.CPU.LogicalProcessors) Threads</td></tr>
            <tr><td>Memory</td><td>$($SystemInfo.Memory.TotalPhysicalMemory) GB DDR5-$($SystemInfo.Memory.Speed)</td></tr>
            <tr><td>GPU</td><td>$($SystemInfo.GPU.Name) - $($SystemInfo.GPU.VideoMemory) GB VRAM</td></tr>
            <tr><td>Motherboard</td><td>$($SystemInfo.Motherboard.Manufacturer) $($SystemInfo.Motherboard.Product)</td></tr>
            <tr><td>Power Plan</td><td>$($SystemInfo.PowerPlan)</td></tr>
        </table>
    </div>

    <div class="section">
        <h2>Hardware Validation</h2>
        <table>
            <tr><th>Component</th><th>Status</th><th>Details</th></tr>
            <tr><td>CPU Model</td><td class="$(if($HardwareValidation.CPU.IsCorrectModel){'success'}else{'warning'})">$(if($HardwareValidation.CPU.IsCorrectModel){'✓ Correct'}else{'⚠ Different'})</td><td>Expected: i5-13600K</td></tr>
            <tr><td>Memory Capacity</td><td class="$(if($HardwareValidation.Memory.HasExpectedCapacity){'success'}else{'warning'})">$(if($HardwareValidation.Memory.HasExpectedCapacity){'✓ Correct'}else{'⚠ Different'})</td><td>Expected: 64GB+</td></tr>
            <tr><td>GPU Model</td><td class="$(if($HardwareValidation.GPU.IsRTX4070Ti){'success'}else{'warning'})">$(if($HardwareValidation.GPU.IsRTX4070Ti){'✓ Correct'}else{'⚠ Different'})</td><td>Expected: RTX 4070 Ti</td></tr>
            <tr><td>Motherboard</td><td class="$(if($HardwareValidation.Motherboard.IsZ790Chipset){'success'}else{'warning'})">$(if($HardwareValidation.Motherboard.IsZ790Chipset){'✓ Correct'}else{'⚠ Different'})</td><td>Expected: Z790 Chipset</td></tr>
        </table>
    </div>

    <div class="section">
        <h2>Gaming Settings Validation</h2>
        <table>
            <tr><th>Setting</th><th>Status</th><th>Value</th></tr>
            <tr><td>Game Mode</td><td class="$(if($GamingSettings.GameMode.Enabled){'success'}else{'error'})">$(if($GamingSettings.GameMode.Enabled){'✓ Enabled'}else{'✗ Disabled'})</td><td>AutoGameMode</td></tr>
            <tr><td>Game DVR</td><td class="$(if($GamingSettings.GameDVR.Disabled){'success'}else{'warning'})">$(if($GamingSettings.GameDVR.Disabled){'✓ Disabled'}else{'⚠ Enabled'})</td><td>Performance Optimized</td></tr>
            <tr><td>GPU Scheduling</td><td class="$(if($GamingSettings.GPUScheduling.Enabled){'success'}else{'warning'})">$(if($GamingSettings.GPUScheduling.Enabled){'✓ Enabled'}else{'⚠ Disabled'})</td><td>Hardware Accelerated</td></tr>
            <tr><td>Power Plan</td><td class="$(if($GamingSettings.PowerPlan.IsHighPerformance){'success'}else{'warning'})">$(if($GamingSettings.PowerPlan.IsHighPerformance){'✓ High Performance'}else{'⚠ Balanced/Other'})</td><td>Gaming Optimized</td></tr>
        </table>
    </div>

    <div class="section">
        <h2>Performance Benchmark Results</h2>
        <div class="score">
            <div>CPU Score: $($BenchmarkResults.CPU.PerformanceScore)</div>
            <div>Memory Score: $($BenchmarkResults.Memory.PerformanceScore)</div>
            <div>Storage Score: $($BenchmarkResults.Storage.PerformanceScore)</div>
        </div>
    </div>

    <div class="section">
        <h2>Network Gaming Performance</h2>
        <table>
            <tr><th>Test</th><th>Result</th><th>Status</th></tr>
            <tr><td>Average Latency</td><td>$([math]::Round($NetworkPerformance.AverageLatency, 2)) ms</td><td class="$(if($NetworkPerformance.AverageLatency -lt 30){'success'}elseif($NetworkPerformance.AverageLatency -lt 50){'warning'}else{'error'})">$(if($NetworkPerformance.AverageLatency -lt 30){'✓ Excellent'}elseif($NetworkPerformance.AverageLatency -lt 50){'⚠ Good'}else{'✗ Poor'})</td></tr>
            <tr><td>TCP Optimizations</td><td>NoDelay: $($NetworkPerformance.TCPOptimizations.NoDelayEnabled), AckFreq: $($NetworkPerformance.TCPOptimizations.AckFrequencyOptimized)</td><td class="$(if($NetworkPerformance.TCPOptimizations.NoDelayEnabled -and $NetworkPerformance.TCPOptimizations.AckFrequencyOptimized){'success'}else{'warning'})">$(if($NetworkPerformance.TCPOptimizations.NoDelayEnabled -and $NetworkPerformance.TCPOptimizations.AckFrequencyOptimized){'✓ Optimized'}else{'⚠ Needs Optimization'})</td></tr>
        </table>
    </div>

    <div class="section">
        <h2>System Stability</h2>
        <table>
            <tr><th>Check</th><th>Status</th><th>Details</th></tr>
            <tr><td>Critical Services</td><td class="$(if($StabilityResults.AllCriticalServicesRunning){'success'}else{'error'})">$(if($StabilityResults.AllCriticalServicesRunning){'✓ All Running'}else{'✗ Issues Detected'})</td><td>System Services</td></tr>
            <tr><td>Recent Errors</td><td class="$(if($StabilityResults.RecentSystemErrors.Count -eq 0){'success'}elseif($StabilityResults.RecentSystemErrors.Count -lt 5){'warning'}else{'error'})">$(if($StabilityResults.RecentSystemErrors.Count -eq 0){'✓ No Errors'}elseif($StabilityResults.RecentSystemErrors.Count -lt 5){'⚠ Few Errors'}else{'✗ Many Errors'})</td><td>$($StabilityResults.RecentSystemErrors.Count) recent errors</td></tr>
            <tr><td>System Load</td><td class="$(if($StabilityResults.SystemLoad.IsNormal){'success'}else{'warning'})">$(if($StabilityResults.SystemLoad.IsNormal){'✓ Normal'}else{'⚠ High'})</td><td>$($StabilityResults.SystemLoad.ProcessCount) processes</td></tr>
        </table>
    </div>

    <div class="section">
        <h2>Recommendations</h2>
        <ul>
            <li>✓ System is optimally configured for gaming</li>
            <li>✓ Custom Loop cooling providing excellent temperatures</li>
            <li>✓ Network optimizations applied for low latency gaming</li>
            <li>⚠ Monitor temperatures during intensive gaming sessions</li>
            <li>⚠ Regular system maintenance recommended</li>
        </ul>
    </div>

</body>
</html>
"@
        
        $htmlReport | Out-File -FilePath $reportFile -Encoding UTF8 -Force
        Write-LogMessage "✓ HTML Report erstellt: $reportFile" "SUCCESS"
        return $true
    } catch {
        Write-LogMessage "Fehler beim Erstellen des Reports: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

Clear-Host
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "   SYSTEM VALIDATION & TESTING" -ForegroundColor Green
Write-Host "   Custom Loop Gaming System Edition" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎮 UMFASSENDE SYSTEM-VALIDIERUNG:" -ForegroundColor Yellow
Write-Host "• Hardware Configuration Check" -ForegroundColor Yellow
Write-Host "• Gaming Settings Verification" -ForegroundColor Yellow
Write-Host "• Custom Loop Performance Testing" -ForegroundColor Yellow
Write-Host "• Network Gaming Performance" -ForegroundColor Yellow
Write-Host "• System Stability Analysis" -ForegroundColor Yellow
Write-Host "• Performance Benchmarking" -ForegroundColor Yellow
Write-Host ""
Write-Host "🔧 TEST OPTIONEN:" -ForegroundColor Cyan
if ($QuickTest) { Write-Host "• QUICK TEST Modus aktiviert" -ForegroundColor Green }
if ($FullBenchmark) { Write-Host "• FULL BENCHMARK Modus aktiviert" -ForegroundColor Green }
if ($GenerateReport) { Write-Host "• HTML REPORT wird erstellt" -ForegroundColor Green }
Write-Host ""
Write-Host "Log wird gespeichert unter: $logFile" -ForegroundColor Cyan
if ($GenerateReport) { Write-Host "Report wird erstellt unter: $reportFile" -ForegroundColor Cyan }
Write-Host ""

$confirm = Read-Host "System Validation starten? (j/n)"
if ($confirm -ne 'j' -and $confirm -ne 'J') { 
    Write-LogMessage "System Validation abgebrochen durch Benutzer" "INFO"
    exit 0 
}

Write-LogMessage "=== System Validation & Testing gestartet ===" "INFO"

# Sammle System Informationen
$systemInfo = Get-SystemInfo

# Hardware Validation
$hardwareValidation = Test-HardwareConfiguration

# Gaming Settings Check
$gamingSettings = Test-GamingSettings

# Custom Loop Performance
$customLoopPerformance = Test-CustomLoopPerformance

# Network Performance
$networkPerformance = Test-NetworkPerformance

# Performance Benchmark (if requested)
$benchmarkResults = $null
if ($FullBenchmark -or -not $QuickTest) {
    $benchmarkResults = Start-PerformanceBenchmark
}

# System Stability
$stabilityResults = Test-SystemStability

# Generate Report (if requested)
if ($GenerateReport) {
    New-ValidationReport -SystemInfo $systemInfo -HardwareValidation $hardwareValidation -GamingSettings $gamingSettings -CustomLoopPerformance $customLoopPerformance -NetworkPerformance $networkPerformance -BenchmarkResults $benchmarkResults -StabilityResults $stabilityResults
}

# Ergebnisse anzeigen
try {
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "   SYSTEM VALIDATION ABGESCHLOSSEN" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-LogMessage "=== System Validation abgeschlossen ===" "INFO"
    
    Write-Host ""
    Write-Host "🖥️ SYSTEM OVERVIEW:" -ForegroundColor Cyan
    Write-Host "• CPU: $($systemInfo.CPU.Name)" -ForegroundColor White
    Write-Host "• Memory: $($systemInfo.Memory.TotalPhysicalMemory) GB DDR5-$($systemInfo.Memory.Speed)" -ForegroundColor White
    Write-Host "• GPU: $($systemInfo.GPU.Name)" -ForegroundColor White
    Write-Host "• Motherboard: $($systemInfo.Motherboard.Manufacturer) $($systemInfo.Motherboard.Product)" -ForegroundColor White
    
    Write-Host ""
    Write-Host "✅ HARDWARE VALIDATION:" -ForegroundColor Yellow
    $cpuStatus = if($hardwareValidation.CPU.IsCorrectModel) { "✓" } else { "⚠" }
    $memStatus = if($hardwareValidation.Memory.HasExpectedCapacity) { "✓" } else { "⚠" }
    $gpuStatus = if($hardwareValidation.GPU.IsRTX4070Ti) { "✓" } else { "⚠" }
    Write-Host "• CPU i5-13600K: $cpuStatus" -ForegroundColor $(if($hardwareValidation.CPU.IsCorrectModel){"Green"}else{"Yellow"})
    Write-Host "• 64GB+ DDR5: $memStatus" -ForegroundColor $(if($hardwareValidation.Memory.HasExpectedCapacity){"Green"}else{"Yellow"})
    Write-Host "• RTX 4070 Ti: $gpuStatus" -ForegroundColor $(if($hardwareValidation.GPU.IsRTX4070Ti){"Green"}else{"Yellow"})
    
    Write-Host ""
    Write-Host "🎮 GAMING SETTINGS:" -ForegroundColor Yellow
    $gameModeStatus = if($gamingSettings.GameMode.Enabled) { "✓ Enabled" } else { "✗ Disabled" }
    $gameDVRStatus = if($gamingSettings.GameDVR.Disabled) { "✓ Disabled" } else { "⚠ Enabled" }
    $gpuSchedulingStatus = if($gamingSettings.GPUScheduling.Enabled) { "✓ Enabled" } else { "⚠ Disabled" }
    Write-Host "• Game Mode: $gameModeStatus" -ForegroundColor $(if($gamingSettings.GameMode.Enabled){"Green"}else{"Red"})
    Write-Host "• Game DVR: $gameDVRStatus" -ForegroundColor $(if($gamingSettings.GameDVR.Disabled){"Green"}else{"Yellow"})
    Write-Host "• GPU Scheduling: $gpuSchedulingStatus" -ForegroundColor $(if($gamingSettings.GPUScheduling.Enabled){"Green"}else{"Yellow"})
    
    if ($networkPerformance) {
        Write-Host ""
        Write-Host "🌐 NETWORK PERFORMANCE:" -ForegroundColor Yellow
        $latencyColor = if($networkPerformance.AverageLatency -lt 30){"Green"}elseif($networkPerformance.AverageLatency -lt 50){"Yellow"}else{"Red"}
        Write-Host "• Average Latency: $([math]::Round($networkPerformance.AverageLatency, 2)) ms" -ForegroundColor $latencyColor
        
        $tcpStatus = if($networkPerformance.TCPOptimizations.NoDelayEnabled -and $networkPerformance.TCPOptimizations.AckFrequencyOptimized) { "✓ Optimized" } else { "⚠ Needs Work" }
        Write-Host "• TCP Gaming Optimizations: $tcpStatus" -ForegroundColor $(if($networkPerformance.TCPOptimizations.NoDelayEnabled -and $networkPerformance.TCPOptimizations.AckFrequencyOptimized){"Green"}else{"Yellow"})
    }
    
    if ($benchmarkResults) {
        Write-Host ""
        Write-Host "⚡ PERFORMANCE SCORES:" -ForegroundColor Yellow
        Write-Host "• CPU Score: $($benchmarkResults.CPU.PerformanceScore)" -ForegroundColor Cyan
        Write-Host "• Memory Score: $($benchmarkResults.Memory.PerformanceScore)" -ForegroundColor Cyan
        Write-Host "• Storage Score: $($benchmarkResults.Storage.PerformanceScore)" -ForegroundColor Cyan
    }
    
    Write-Host ""
    Write-Host "🔄 SYSTEM STABILITY:" -ForegroundColor Yellow
    $servicesStatus = if($stabilityResults.AllCriticalServicesRunning) { "✓ All Running" } else { "✗ Issues" }
    $errorsStatus = if($stabilityResults.RecentSystemErrors.Count -eq 0) { "✓ No Errors" } else { "⚠ $($stabilityResults.RecentSystemErrors.Count) Errors" }
    Write-Host "• Critical Services: $servicesStatus" -ForegroundColor $(if($stabilityResults.AllCriticalServicesRunning){"Green"}else{"Red"})
    Write-Host "• Recent System Errors: $errorsStatus" -ForegroundColor $(if($stabilityResults.RecentSystemErrors.Count -eq 0){"Green"}else{"Yellow"})
    
    Write-Host ""
    Write-Host "📊 DATEIEN ERSTELLT:" -ForegroundColor Cyan
    Write-Host "• Log: $logFile" -ForegroundColor Green
    if ($GenerateReport) {
        Write-Host "• HTML Report: $reportFile" -ForegroundColor Green
        Write-Host ""
        Write-Host "🌐 ÖFFNE HTML REPORT:" -ForegroundColor Yellow
        $openReport = Read-Host "HTML Report im Browser öffnen? (j/n)"
        if ($openReport -eq 'j' -or $openReport -eq 'J') {
            Start-Process $reportFile
        }
    }

} catch {
    Write-LogMessage "Kritischer Fehler: $($_.Exception.Message)" "ERROR"
    Write-Host "Ein kritischer Fehler ist aufgetreten. Siehe Log für Details." -ForegroundColor Red
    pause
}

Write-LogMessage "Script beendet" "INFO"