# 💻 LAPTOP WIEDER SCHNELL MACHEN - ANLEITUNG

Diese Anleitung gehört zu **`Laptop_Speed_Optimization.ps1`** und ist speziell für
**langsame Windows-Laptops** gedacht ("alles lädt ewig", langer Bootvorgang, hakelige Bedienung).

> ⚠️ **WICHTIG:** Die übrigen Skripte in diesem Repository
> (`Windows_Gaming_Optimization.ps1`, `Windows_Registry_Gaming_Optimizations.ps1`,
> `Windows_Services_Gaming_Optimization.ps1`, `GPU_Tweak_III_Setup.ps1`, ...)
> sind für den **Desktop-PC mit Custom-Wasserkühlung** gebaut.
> **NICHT auf dem Laptop ausführen!** Sie deaktivieren u. a. Thermal Throttling
> und C-States - auf einem Laptop führt das zu Überhitzung, Abstürzen und
> leerem Akku. Der Laptop bekommt hier sein eigenes, sicheres Skript.

---

## 🚀 SCHNELLSTART (3 Schritte)

1. **Beide Dateien auf den Laptop kopieren** (in denselben Ordner):
   - `Laptop_Speed_Optimization.ps1`
   - `Laptop_Optimierung_Start.bat`

2. **Doppelklick auf `Laptop_Optimierung_Start.bat`**
   → Windows-Abfrage (UAC) mit **"Ja"** bestätigen.

3. Im Menü wählen:
   - **[1] Nur Analyse** → zeigt nur, *warum* der Laptop langsam ist, ändert **nichts**.
     👉 **Beim ersten Mal empfohlen!**
   - **[2] Komplette Optimierung** → Analyse + Bereinigung + alle Optimierungen.

Danach: **Neu starten** (Start → Ein/Aus → *Neu starten* - nicht nur den Deckel zuklappen!).

**Ergebnis-Dateien auf dem Desktop:**

| Datei | Inhalt |
|---|---|
| `Laptop_Optimierung_Bericht_*.txt` | Diagnose + Empfehlungen + was gemacht wurde |
| `Laptop_Optimierung_*.log` | Vollständiges Protokoll |
| `Laptop_Optimierung_Backup_*/` | Wiederherstellungspunkt-Info + Registry-Backups |

---

## 🔍 WAS DIE ANALYSE PRÜFT

Das Skript sucht die **echten Ursachen** für einen langsamen Laptop und sortiert sie nach Wichtigkeit:

| Prüfung | Warum wichtig |
|---|---|
| **HDD oder SSD?** | Eine HDD ist Ursache Nr. 1 für "alles lädt ewig". |
| **Festplatten-Zustand (SMART)** | Ein sterbendes Laufwerk macht alles extrem langsam. |
| **Freier Speicher auf C:** | Unter ~20 GB frei wird Windows zäh. |
| **RAM-Größe & -Auslastung** | Unter 8 GB / über 85 % voll → ständiges Auslagern. |
| **Größte RAM-Verbraucher** | Zeigt die Top-5-Prozesse. |
| **Tage seit echtem Neustart** | "Herunterfahren" ist wegen Schnellstart KEIN echter Neustart! |
| **Anzahl Autostart-Programme** | Jedes Programm verlängert den Start. |
| **Energieplan** | Energiesparmodus drosselt die CPU massiv. |
| **Ausstehende Updates/Neustarts** | Halb installierte Updates bremsen im Hintergrund. |
| **Defender-Status / letzter Scan** | Malware & doppelte Virenscanner sind häufige Bremsen. |
| **Windows-10-Support-Ende** | Seit Okt. 2025 keine regulären Sicherheitsupdates mehr. |

---

## 🧹 WAS DIE OPTIMIERUNG MACHT (Modus 2)

| Phase | Aktion | Umkehrbar? |
|---|---|---|
| Backup | Wiederherstellungspunkt + Registry-Exporte + Dienste-Liste | - |
| Bereinigung | Temp-Ordner, Windows-Update-Cache, Thumbnail-Cache | Caches bauen sich neu auf |
| Storage Sense | Automatische Aufräumfunktion von Windows aktivieren | Einstellungen → System → Speicher |
| Autostart | Deaktiviert bekannte Bremsen (Spotify, Discord, Steam, Adobe-/Java-Updater, Edge-Autostart, Teams, ...) | ✅ Task-Manager → Autostart → *Aktivieren* |
| Visuelle Effekte | Animationen/Transparenz aus, **Schriftglättung & Vorschaubilder bleiben an** | Systemsteuerung → Leistungsoptionen |
| Windows | Werbung/Vorschläge aus, Web-Suche im Startmenü aus, Widgets aus, Game DVR aus | Jeweils in den Einstellungen |
| Energieplan | Nur falls "Energiesparmodus" aktiv → wechselt auf "Ausbalanciert" | `powercfg` / Systemsteuerung |
| Dienste | Nur Telemetrie/Fax/Demo-Dienste; **SysMain nur bei HDD** | ✅ Backup: `Dienste_Zustand.csv` |
| Bloatware | Entfernt Candy Crush, Bing-Apps, 3D-Viewer, Netflix & Co. **Behält:** Store, Fotos, Rechner, Kamera, WhatsApp, Spotify, Office, Phone Link | Microsoft Store (neu installieren) |

**Bewusst NICHT angefasst:** Windows Defender, Firewall, UAC, Windows Update,
Netzwerk, Treiber, Thermal-Management, OneDrive-Sync, Auslagerungsdatei.

### Parameter (für Fortgeschrittene)

```powershell
.\Laptop_Speed_Optimization.ps1 -AnalyseOnly    # nur Diagnose, keine Änderungen
.\Laptop_Speed_Optimization.ps1 -DeepClean      # zusätzlich DISM-Bereinigung + Papierkorb (10-30 Min)
.\Laptop_Speed_Optimization.ps1 -QuietMode      # keine Rückfragen (Automatisierung)
.\Laptop_Speed_Optimization.ps1 -SkipBackup     # ohne Backup (nicht empfohlen)
```

---

## 🔧 MANUELLE MASSNAHMEN (bringen oft am meisten!)

Software-Tweaks haben Grenzen. Diese Schritte in dieser Reihenfolge durchgehen:

1. **Echter Neustart** - Start → Ein/Aus → *Neu starten*.
2. **Windows Update** - Einstellungen → Windows Update → so oft ausführen,
   bis "Auf dem neuesten Stand" erscheint (inkl. optionaler Treiber-Updates).
3. **Vollständiger Virenscan** - Windows-Sicherheit → Viren- & Bedrohungsschutz
   → Scanoptionen → *Vollständige Überprüfung*.
4. **Doppelte Virenscanner entfernen** - vorinstallierte McAfee-/Norton-/Avast-Testversionen
   deinstallieren (Einstellungen → Apps). Der eingebaute Defender reicht.
5. **Ungenutzte Programme deinstallieren** - Einstellungen → Apps → nach Größe sortieren.
6. **Browser aufräumen** - unnötige Erweiterungen entfernen, nicht 40 Tabs offen halten;
   Browser-Cache über die Browser-Einstellungen leeren.
7. **Staub entfernen** - Lüftungsschlitze mit Druckluft ausblasen (Laptop AUS!).
   Staub → Hitze → CPU drosselt → Laptop wird langsam. Bei alten Laptops ggf.
   Wärmeleitpaste erneuern lassen.
8. **Autostart nachkontrollieren** - Task-Manager (`Strg+Umschalt+Esc`) → *Autostart*:
   alles deaktivieren, was nicht sofort nach dem Einschalten gebraucht wird.

### 💰 Hardware-Upgrades (wenn Software nicht reicht)

| Upgrade | Kosten (ca.) | Wirkung |
|---|---|---|
| **SSD statt HDD** | 30-60 EUR | 🚀🚀🚀 Boot & Ladezeiten 5-10x schneller - **wichtigstes Upgrade überhaupt** |
| **RAM auf 16 GB** | 30-60 EUR | 🚀🚀 Kein ständiges Auslagern, flüssiges Multitasking |
| **Akku/Netzteil prüfen** | variabel | Defektes Netzteil → Laptop drosselt dauerhaft |

Ob eine HDD verbaut ist, zeigt die Analyse - oder selbst nachsehen:
Task-Manager → *Leistung* → "Datenträger (C:)" zeigt **HDD** oder **SSD**.

---

## ⏪ RÜCKGÄNGIG MACHEN

| Änderung | Rückweg |
|---|---|
| Alles auf einmal | Systemwiederherstellung: `rstrui.exe` → Punkt "Laptop Speed Optimization" |
| Autostart-Programm | Task-Manager → Autostart → Rechtsklick → *Aktivieren* |
| Registry-Werte | Doppelklick auf die `.reg`-Dateien im Backup-Ordner |
| Dienst | `Set-Service -Name SysMain -StartupType Automatic` (Original-Werte: `Dienste_Zustand.csv`) |
| Visuelle Effekte | Systemsteuerung → System → Erweiterte Systemeinstellungen → Leistung |
| Entfernte Apps | Microsoft Store → App suchen → installieren |

---

## ❓ FAQ

**Der Laptop ist nach dem Skript immer noch langsam - warum?**
Dann liegt es fast sicher an der Hardware (HDD, zu wenig RAM, Staub/Hitze,
sterbende Festplatte) oder an Malware. Den Bericht auf dem Desktop lesen -
die Diagnose sortiert die Ursachen nach Wichtigkeit.

**Kann ich das Skript mehrfach ausführen?**
Ja, es ist wiederholbar. Bereits erledigte Punkte werden übersprungen bzw. erneut geprüft.

**Warum wird auf dem Laptop nicht "Höchstleistung" aktiviert?**
Auf Laptops bringt das im Alltag fast nichts, erzeugt aber Hitze und leert den
Akku. Hitze führt zu Drosselung - der Laptop wird dadurch *langsamer*, nicht
schneller. Für Gaming am Netzteil: Windows-Leistungsregler auf "Beste Leistung".

**Ist etwas davon gefährlich?**
Das Skript fasst weder Sicherheitsfunktionen noch Treiber oder das
Thermal-Management an, erstellt vorher einen Wiederherstellungspunkt und
Registry-Backups, und alle Änderungen sind dokumentiert umkehrbar.

**Wann hilft nur noch Windows neu installieren?**
Wenn nach allen Maßnahmen (inkl. Virenscan und Hardware-Check) weiterhin alles
zäh ist: Einstellungen → System → Wiederherstellung → *PC zurücksetzen*
("Eigene Dateien beibehalten"). Vorher Daten sichern!

---

**Version:** 1.0 - Juli 2026
**Gehört zu:** Gaming_Optimization Repository (Laptop-Zweig)
