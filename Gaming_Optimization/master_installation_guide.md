# 🎮 GAMING PC OPTIMIERUNG - MASTER GUIDE
## ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Edition

---

## 📦 PAKET INHALT

Diese Gaming-Optimierung enthält **7 Haupt-Skripte** für vollständige System-Optimierung:

### 1️⃣ **Windows_Gaming_Optimization.ps1**
**Zweck:** Basis Windows Gaming-Optimierung
- Game Mode Aktivierung
- GPU Scheduling (Hardware-beschleunigt)
- Ultimate/High Performance Power Plan
- Memory Management für DDR5-6600
- Custom Loop Thermal Settings
- Netzwerk Gaming-Optimierung

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 2-3 Minuten  
**Neustart:** Erforderlich

---

### 2️⃣ **Windows_Bloatware_Removal.ps1** (Angepasste Version)
**Zweck:** Entfernt Windows Bloatware, behält wichtige Apps
- Entfernt: Bing Apps, Candy Crush, Netflix, 3D Viewer, etc.
- **BEHÄLT:** WhatsApp, Spotify, Office Apps, Your Phone, Microsoft Store
- Deaktiviert unnötige Windows Features
- Start Menu Bereinigung

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 5-10 Minuten  
**Neustart:** Empfohlen  
**Backup:** Automatisch erstellt

---

### 3️⃣ **Windows_Services_Gaming_Optimization.ps1**
**Zweck:** Optimiert Windows Services für Gaming
- Deaktiviert Telemetry & Tracking
- Entfernt unnötige Background-Services
- Behält Gaming-kritische Services
- Optimiert Scheduled Tasks

**WICHTIG:** Bereits in Ihren Projektdateien vorhanden!

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 3-5 Minuten  
**Neustart:** Erforderlich

---

### 4️⃣ **Windows_Registry_Gaming_Optimizations.ps1**
**Zweck:** Registry-Optimierungen für Gaming Performance
- Multimedia System Profile
- Network Gaming Optimizations (TCP/IP)
- GPU Preemption Settings
- Custom Loop Thermal Management
- Pro Audio Profile

**WICHTIG:** Bereits in Ihren Projektdateien vorhanden!

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 2-3 Minuten  
**Neustart:** Erforderlich  
**Backup:** Registry-Backup automatisch

---

### 5️⃣ **Network_Gaming_Optimization.ps1**
**Zweck:** Netzwerk-Optimierung für niedrige Latenz
- TCP/IP Stack Gaming-optimiert
- Network Adapter Settings
- Gaming DNS (Cloudflare)
- QoS Policies
- Firewall Gaming-Ports

**WICHTIG:** Bereits in Ihren Projektdateien vorhanden!

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 2-3 Minuten  
**Neustart:** Optional

---

### 6️⃣ **Setup_Monitoring_Tools.ps1**
**Zweck:** Installiert und konfiguriert Monitoring Tools
- HWiNFO64 (Custom Loop Monitoring)
- MSI Afterburner (GPU Tweaking)
- CPU-Z (Hardware Info)
- CrystalDiskInfo (SSD Health)
- Process Lasso (Gaming Priority)

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 10-15 Minuten (Downloads)  
**Internet:** Erforderlich

---

### 7️⃣ **MSI_Afterburner_Backup.ps1**
**Zweck:** Backup und Gaming Profile für RTX 4070 Ti
- Automatisches Backup
- 5 Gaming Profile (Performance, Undervolt, Streaming, Silent, Maximum)
- Fan Curve Optimization
- RivaTuner OSD Configuration

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 1-2 Minuten  
**Voraussetzung:** MSI Afterburner installiert

---

### 8️⃣ **System_Validation.ps1**
**Zweck:** Umfassende System-Validierung und Testing
- Hardware Configuration Check
- Gaming Settings Verification
- Custom Loop Performance Testing
- Network Performance
- Stability Testing
- HTML Report Generation

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 5-10 Minuten  
**Report:** HTML-Datei auf Desktop

---

### 9️⃣ **Gaming_Performance_Launcher.bat**
**Zweck:** Vorbereitung für Gaming Sessions
- System Bereinigung (Temp Files)
- Ultimate Performance aktivieren
- Nicht-Gaming Prozesse beenden
- Custom Loop Monitoring starten
- MSI Afterburner + GPU Tweak III
- Steam starten

**Ausführung:**
```batch
Doppelklick oder Right-Click → "Als Administrator ausführen"
```

**Dauer:** 30 Sekunden  
**Verwendung:** Vor jeder Gaming-Session

---

### 🔟 **Streaming_Setup_Launcher.ps1**
**Zweck:** Vorbereitung für Gaming + Streaming
- OBS Studio AV1 Configuration
- MSI Afterburner Streaming Profile
- Audio Routing Optimization
- Network QoS für Upload
- Custom Loop Monitoring
- Discord Management

**Ausführung:**
```powershell
Right-Click → "Als Administrator ausführen"
```

**Dauer:** 1-2 Minuten  
**Verwendung:** Vor Streaming-Sessions

---

## 🚀 INSTALLATION SCHRITT-FÜR-SCHRITT

### Phase 1: Windows Basis-Optimierung (ZUERST!)

**Reihenfolge ist wichtig!**

1. **Windows Restore Point erstellen**
   ```
   Windows Settings → System → About → System Protection
   → Create Restore Point
   ```

2. **Windows_Gaming_Optimization.ps1** ausführen
   - ⏱️ Dauer: 2-3 Min
   - 🔄 Neustart: **JA**

3. **NEUSTART** 💻

4. **Windows_Bloatware_Removal.ps1** ausführen
   - ⏱️ Dauer: 5-10 Min
   - 🔄 Neustart: **JA**

5. **NEUSTART** 💻

6. **Windows_Services_Gaming_Optimization.ps1** ausführen
   - ⏱️ Dauer: 3-5 Min
   - 🔄 Neustart: **JA**

7. **NEUSTART** 💻

8. **Windows_Registry_Gaming_Optimizations.ps1** ausführen
   - ⏱️ Dauer: 2-3 Min
   - 🔄 Neustart: **JA**

9. **FINALER NEUSTART** 💻

---

### Phase 2: Netzwerk & Monitoring Tools

10. **Network_Gaming_Optimization.ps1** ausführen
    - ⏱️ Dauer: 2-3 Min
    - 🔄 Neustart: Optional

11. **Setup_Monitoring_Tools.ps1** ausführen
    - ⏱️ Dauer: 10-15 Min (Downloads)
    - 🌐 Internet erforderlich
    - 🔄 Neustart: Optional

---

### Phase 3: GPU & Gaming Tools

12. **MSI_Afterburner_Backup.ps1** ausführen
    - ⏱️ Dauer: 1-2 Min
    - Gaming Profile werden erstellt

---

### Phase 4: Validierung & Testing

13. **System_Validation.ps1** ausführen
    - ⏱️ Dauer: 5-10 Min
    - 📊 HTML Report wird erstellt
    - Öffne Report im Browser zur Analyse

---

### Phase 5: Launcher Setup

14. **Gaming_Performance_Launcher.bat**
    - Desktop-Shortcut erstellen
    - Vor jeder Gaming-Session starten

15. **Streaming_Setup_Launcher.ps1**
    - Desktop-Shortcut erstellen
    - Vor Streaming-Sessions starten

---

## ⚙️ MANUELLE EINSTELLUNGEN (ERFORDERLICH!)

### 🖥️ BIOS/UEFI Einstellungen (ASUS Z790-E)

**Advanced Mode → AI Tweaker:**
```
CPU Configuration:
├── XMP/EXPO Profile: Enabled (DDR5-6600)
├── CPU Core Ratio: Per-Core (P-Cores 53, E-Cores 41)
├── AVX Offset: -1
├── CPU SVID: Best Case Scenario
└── LLC: Level 5

Memory Configuration:
├── DRAM Frequency: DDR5-6600
├── DRAM Timing Mode: Auto
├── DRAM Voltage: 1.35V
└── Memory Training: Enabled

Power Configuration:
├── MultiCore Enhancement: Enabled - Remove All Limits
├── CPU Power Limits: Disabled
├── Platform Power Limits: Disabled
└── Thermal Throttling: Disabled (Custom Loop!)
```

**Advanced → CPU Configuration:**
```
├── Intel Turbo Boost: Enabled
├── Hyper-Threading: Enabled
├── C-States: Disabled (Gaming)
└── Intel SpeedStep: Disabled (Gaming)
```

**Advanced → System Agent Configuration:**
```
├── VT-d: Enabled
├── Above 4G Decoding: Enabled
└── Resizable BAR: Enabled (RTX 4070 Ti)
```

---

### 🎮 NVIDIA Control Panel (RTX 4070 Ti)

**Manage 3D Settings → Global:**
```
Low Latency Mode: Ultra
Power Management: Prefer Maximum Performance
Texture Filtering - Quality: High Performance
Vertical Sync: Off (use G-Sync instead)
```

**Display → G-SYNC:**
```
Enable G-SYNC: ✓
Enable for windowed and full screen: ✓
```

---

### 🖥️ Monitor (ASUS VG27AQM1A)

**OSD Settings:**
```
GameVisual: Racing Mode (Competitive)
GamePlus: All Overlays OFF
Refresh Rate: 240Hz
Response Time: Fast (1ms)
VRR/G-Sync: ON
HDR: Auto (manuell umschalten)
```

---

### 💻 Windows Settings

**Settings → Gaming:**
```
Game Mode: ON
Xbox Game Bar: ON (für Steam Integration)
Captures: OFF
```

**Settings → System → Display:**
```
Resolution: 2560x1440
Refresh Rate: 240Hz
Hardware-accelerated GPU Scheduling: ON
```

**Settings → Privacy:**
```
Diagnostics & Feedback: Basic
Activity History: OFF
```

---

## 🎯 VERWENDUNG

### Täglich Gaming:
1. **Gaming_Performance_Launcher.bat** starten
2. Warte 30 Sekunden bis Setup komplett
3. Game starten
4. Custom Loop Temps in HWiNFO64 überwachen

### Streaming:
1. **Streaming_Setup_Launcher.ps1** starten
2. OBS Studio öffnen
3. Profile "RTX_4070Ti_AV1_Streaming" wählen
4. Stream Key eingeben
5. Start Streaming!

### Benchmarking:
1. **Gaming_Performance_Launcher.bat** starten
2. MSI Afterburner → Profile 5 (Maximum)
3. Custom Loop Temps intensiv überwachen!
4. Benchmark starten (3DMark, Heaven)

---

## 📊 ERWARTETE ERGEBNISSE

### System Performance:
- ✅ **Boot Time:** 30-50% schneller
- ✅ **RAM Idle:** 200-500MB weniger
- ✅ **Input Latency:** 2-5ms Reduktion
- ✅ **Frame Times:** Stabilere 1% / 0.1% Lows
- ✅ **Network Latency:** <30ms (Gaming Server)

### Custom Loop Performance:
- ✅ **CPU Gaming:** 55-65°C (vs. 70-80°C Air)
- ✅ **GPU Gaming:** 55-65°C (vs. 70-75°C Air)
- ✅ **CPU Streaming:** 60-70°C
- ✅ **GPU Streaming:** 60-70°C
- ✅ **Coolant:** 40-45°C optimal

### Gaming FPS (Beispiele @ 1440p):
- **Warzone:** 220-240 FPS (Competitive Settings)
- **Satisfactory:** 120-144 FPS (Ultra Settings)
- **Cyberpunk 2077:** 100-120 FPS (Ultra DLSS Quality)
- **CS2:** 300+ FPS (Competitive Settings)

---

## 🔧 TROUBLESHOOTING

### System instabil nach Optimierung?
1. Windows Restore Point wiederherstellen
2. Scripts einzeln ausführen und testen
3. Registry Backup in Script-Ordner nutzen
4. Custom Loop Temperaturen prüfen

### Gaming Performance schlechter?
1. Game Mode prüfen: Win + G → Settings
2. Power Plan: Ultimate Performance aktiv?
3. GPU Scheduling: Settings → Display → Graphics
4. MSI Afterburner: Richtiges Profile aktiv?

### Custom Loop Temps zu hoch?
1. Flow Rate prüfen (mindestens 60 L/h)
2. Radiator-Fans korrekt montiert?
3. Coolant-Level prüfen
4. Thermal Paste Quality (CPU/GPU)

### Netzwerk Latenz hoch?
1. DNS Cache leeren: `ipconfig /flushdns`
2. Network Adapter zurücksetzen
3. QoS Policies prüfen
4. Router Gaming-Modus aktivieren

---

## 📝 WICHTIGE DATEIEN

Nach Installation finden Sie auf dem Desktop:

```
Desktop/
├── Gaming_Optimization_Backup_[DATE]/     (Backups)
├── Bloatware_Removal_Summary.txt          (Was entfernt wurde)
├── Gaming_System_Report_[DATE].html       (Validierungs-Report)
├── MSI_Afterburner_Profile_Guide.txt      (GPU Profile Anleitung)
├── Gaming_Launcher_Log_[DATE].txt         (Launcher Logs)
└── Streaming_Setup_Log_[DATE].txt         (Streaming Logs)
```

---

## ⚠️ WICHTIGE WARNUNGEN

### ❌ NICHT TUN:
- ❌ Thermal Throttling wieder aktivieren (Custom Loop!)
- ❌ Windows Auto-Updates während Gaming
- ❌ Power Saving Modes nutzen
- ❌ MSI Afterburner Curve Editor ohne Tests
- ❌ BIOS Updates während Gaming-Sessions

### ✅ IMMER TUN:
- ✅ Custom Loop Temps überwachen
- ✅ Windows Restore Point vor großen Änderungen
- ✅ MSI Afterburner Profile testen (30min+)
- ✅ Backup von BIOS Settings
- ✅ Monitoring Tools im Background laufen lassen

---

## 🆘 SUPPORT & RESOURCES

### Nützliche Links:
- **MSI Afterburner:** https://www.msi.com/Landing/afterburner
- **HWiNFO64:** https://www.hwinfo.com/
- **OBS Studio:** https://obsproject.com/
- **NVIDIA Drivers:** https://www.nvidia.com/drivers

### Community:
- **Reddit:** r/buildapc, r/overclocking, r/watercooling
- **Discord:** Linus Tech Tips, Gamers Nexus
- **YouTube:** JayzTwoCents, Gamers Nexus, Hardware Unboxed

---

## 📈 WARTUNGS-CHECKLISTE

### Wöchentlich:
- [ ] Custom Loop Temps prüfen
- [ ] Disk Cleanup ausführen
- [ ] GPU Driver Updates prüfen

### Monatlich:
- [ ] Custom Loop Flow Rate prüfen
- [ ] MSI Afterburner Backup aktualisieren
- [ ] System Validation erneut ausführen
- [ ] BIOS Updates prüfen (vorsichtig!)

### Alle 6 Monate:
- [ ] Custom Loop Coolant austauschen
- [ ] Thermal Paste erneuern (optional)
- [ ] Radiator reinigen
- [ ] Vollständige Windows Reinstall erwägen

---

## 🎉 FERTIG!

Ihr Gaming-System ist nun vollständig optimiert für:
- ✅ Maximale Gaming Performance
- ✅ Niedrigste Input Latency
- ✅ Optimale Custom Loop Nutzung
- ✅ Streaming-Ready (AV1)
- ✅ Stable 240Hz VRR Gaming

**Viel Spaß beim Gaming! 🎮**

---

## 📜 VERSION INFO

**Master Guide Version:** 3.0  
**Datum:** September 2025  
**System:** ASUS Z790-E + i5-13600K + RTX 4070 Ti TUF Gaming OC  
**Custom Loop:** Vollständig integriert  
**Author:** Gaming Optimization Scripts

---

**Ende des Master Guides**