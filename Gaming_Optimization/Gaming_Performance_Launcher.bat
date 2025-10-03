@echo off
REM =====================================================================
REM GAMING PERFORMANCE LAUNCHER
REM Für ASUS Z790-E + i5-13600K + RTX 4070 Ti Custom Loop Setup
REM Version: 3.0 - September 2025 Optimiert
REM =====================================================================

color 0A
title Gaming Performance Launcher - Custom Loop Edition

echo ================================================================
echo    GAMING PERFORMANCE LAUNCHER - CUSTOM LOOP EDITION
echo    ASUS Z790-E + i5-13600K + RTX 4070 Ti TUF Gaming
echo ================================================================
echo.

REM Log-Datei erstellen
set LOG_FILE=%USERPROFILE%\Desktop\Gaming_Launcher_Log_%date:~-4,4%-%date:~-10,2%-%date:~-7,2%_%time:~0,2%-%time:~3,2%.txt
echo Gaming Performance Launcher gestartet: %date% %time% > "%LOG_FILE%"

echo Bereite Gaming Performance Setup vor...
echo.

REM =====================================================================
REM 1. SYSTEM BEREINIGUNG
REM =====================================================================
echo [1/8] Bereinige System...
echo [1/8] Bereinige System... >> "%LOG_FILE%"

REM Temporäre Dateien bereinigen
echo   - Bereinige temporäre Dateien...
del /q/f/s "%TEMP%\*" >nul 2>&1
del /q/f/s "%LOCALAPPDATA%\Temp\*" >nul 2>&1
del /q/f/s "C:\Windows\Temp\*" >nul 2>&1

REM DirectX Shader Cache bereinigen (optional)
echo   - Bereinige DirectX Shader Cache...
del /q/f/s "%LOCALAPPDATA%\D3DSCache\*" >nul 2>&1

REM Prefetch bereinigen
echo   - Bereinige Prefetch...
del /q/f/s "C:\Windows\Prefetch\*" >nul 2>&1

echo   ✓ System bereinigt >> "%LOG_FILE%"

REM =====================================================================
REM 2. POWER PLAN AKTIVIERUNG
REM =====================================================================
echo [2/8] Aktiviere Ultimate Performance...
echo [2/8] Aktiviere Ultimate Performance... >> "%LOG_FILE%"

REM Ultimate Performance Power Plan aktivieren
powercfg -setactive e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1
if %errorlevel% neq 0 (
    echo   - Ultimate Performance Plan nicht gefunden, verwende High Performance...
    powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
    echo   ⚠ High Performance aktiviert >> "%LOG_FILE%"
) else (
    echo   ✓ Ultimate Performance aktiviert >> "%LOG_FILE%"
)

REM =====================================================================
REM 3. NICHT-GAMING PROZESSE BEENDEN
REM =====================================================================
echo [3/8] Beende nicht-essentielle Prozesse...
echo [3/8] Beende nicht-essentielle Prozesse... >> "%LOG_FILE%"

REM Gaming-störende Prozesse beenden (außer geschützte Apps)
echo   - Beende störende Background-Apps...

REM OneDrive beenden (falls nicht benötigt)
taskkill /im "OneDrive.exe" /f >nul 2>&1

REM Teams beenden (falls nicht benötigt)
taskkill /im "Teams.exe" /f >nul 2>&1
taskkill /im "ms-teams.exe" /f >nul 2>&1

REM Edge Prozesse reduzieren (falls nicht benötigt)
REM taskkill /im "msedge.exe" /f >nul 2>&1

REM BEHALTENE APPS (NICHT beenden):
REM - Discord (für Gaming Kommunikation)
REM - Spotify (Musik während Gaming)
REM - WhatsApp (Kommunikation)
REM - Steam (Gaming Platform)

echo   ✓ Nicht-essentielle Prozesse beendet >> "%LOG_FILE%"

REM =====================================================================
REM 4. CUSTOM LOOP MONITORING STARTEN
REM =====================================================================
echo [4/8] Starte Custom Loop Monitoring...
echo [4/8] Starte Custom Loop Monitoring... >> "%LOG_FILE%"

REM HWiNFO64 starten (Custom Loop Temps)
if exist "C:\Program Files\HWiNFO64\HWiNFO64.exe" (
    echo   - Starte HWiNFO64 für Custom Loop Monitoring...
    start "" "C:\Program Files\HWiNFO64\HWiNFO64.exe" /s
    timeout /t 2 /nobreak >nul
    echo   ✓ HWiNFO64 gestartet >> "%LOG_FILE%"
) else (
    echo   ⚠ HWiNFO64 nicht gefunden - installiere für Custom Loop Monitoring >> "%LOG_FILE%"
)

REM =====================================================================
REM 5. MSI AFTERBURNER & GPU MONITORING
REM =====================================================================
echo [5/8] Starte GPU Monitoring & Tweaking...
echo [5/8] Starte GPU Monitoring... >> "%LOG_FILE%"

REM MSI Afterburner starten
if exist "C:\Program Files (x86)\MSI Afterburner\MSIAfterburner.exe" (
    echo   - Starte MSI Afterburner...
    start "" "C:\Program Files (x86)\MSI Afterburner\MSIAfterburner.exe"
    timeout /t 2 /nobreak >nul
    echo   ✓ MSI Afterburner gestartet >> "%LOG_FILE%"
) else (
    echo   ⚠ MSI Afterburner nicht gefunden >> "%LOG_FILE%"
)

REM GPU Tweak III starten (ASUS TUF Gaming)
if exist "C:\Program Files (x86)\ASUS\GPUTweak3\GPUTweak3.exe" (
    echo   - Starte GPU Tweak III...
    start "" "C:\Program Files (x86)\ASUS\GPUTweak3\GPUTweak3.exe"
    timeout /t 2 /nobreak >nul
    echo   ✓ GPU Tweak III gestartet >> "%LOG_FILE%"
)

REM =====================================================================
REM 6. GAMING SERVICES AKTIVIEREN
REM =====================================================================
echo [6/8] Aktiviere Gaming Services...
echo [6/8] Aktiviere Gaming Services... >> "%LOG_FILE%"

REM Game Mode aktivieren (falls deaktiviert)
powershell -Command "Set-ItemProperty -Path 'HKCU:\Software\Microsoft\GameBar' -Name 'AutoGameModeEnabled' -Value 1 -Type DWord -Force" >nul 2>&1
echo   ✓ Game Mode aktiviert >> "%LOG_FILE%"

REM Windows Audio Service priorisieren
sc config Audiosrv start= auto >nul 2>&1
net start Audiosrv >nul 2>&1

REM =====================================================================
REM 7. NETZWERK OPTIMIERUNG
REM =====================================================================
echo [7/8] Optimiere Netzwerk für Gaming...
echo [7/8] Optimiere Netzwerk... >> "%LOG_FILE%"

REM DNS Cache leeren
ipconfig /flushdns >nul 2>&1
echo   ✓ DNS Cache geleert >> "%LOG_FILE%"

REM Netzwerk-Reset (nur bei Problemen)
REM netsh winsock reset >nul 2>&1
REM netsh int ip reset >nul 2>&1

REM =====================================================================
REM 8. GAMING PLATFORM STARTEN
REM =====================================================================
echo [8/8] Bereite Gaming Platforms vor...
echo [8/8] Gaming Platforms... >> "%LOG_FILE%"

REM Steam starten (falls installiert)
if exist "C:\Program Files (x86)\Steam\Steam.exe" (
    echo   - Starte Steam...
    start "" "C:\Program Files (x86)\Steam\Steam.exe" -silent
    echo   ✓ Steam gestartet >> "%LOG_FILE%"
)

REM Epic Games Launcher (optional, auskommentiert)
REM if exist "C:\Program Files (x86)\Epic Games\Launcher\Portal\Binaries\Win64\EpicGamesLauncher.exe" (
REM     start "" "C:\Program Files (x86)\Epic Games\Launcher\Portal\Binaries\Win64\EpicGamesLauncher.exe" -silent
REM )

REM =====================================================================
REM ABSCHLUSS
REM =====================================================================
echo.
echo ================================================================
echo    GAMING PERFORMANCE SETUP ABGESCHLOSSEN!
echo ================================================================
echo.
echo ✓ System bereinigt und optimiert
echo ✓ Ultimate/High Performance Power Plan aktiv
echo ✓ Custom Loop Monitoring gestartet (HWiNFO64)
echo ✓ GPU Tools gestartet (MSI Afterburner / GPU Tweak III)
echo ✓ Game Mode aktiviert
echo ✓ Netzwerk optimiert
echo ✓ Gaming Platforms bereit (Steam)
echo.
echo 🎮 CUSTOM LOOP STATUS:
echo    - CPU Temps: Überwache in HWiNFO64 (Ziel: unter 70°C)
echo    - GPU Temps: Überwache in MSI Afterburner (Ziel: unter 65°C)
echo    - Coolant Temps: Prüfe Custom Loop Flow (Ziel: unter 45°C)
echo.
echo 📊 MONITORING TOOLS:
echo    - HWiNFO64: System Tray für Custom Loop Temps
echo    - MSI Afterburner: OSD für FPS + GPU Stats
echo    - GPU Tweak III: ASUS TUF Gaming Features
echo.
echo ⚡ SYSTEM BEREIT FÜR:
echo    - Warzone / FPS Gaming (240Hz VRR optimiert)
echo    - AAA Single Player (HDR optional)
echo    - Satisfactory / Sandbox Games
echo    - Custom Loop Performance Monitoring
echo.
echo 🎯 EMPFOHLENE EINSTELLUNGEN:
echo    - Monitor: 240Hz aktiviert, G-Sync ON
echo    - MSI Afterburner: Profile 1 (Gaming) oder 2 (Undervolt)
echo    - Steam Overlay: Shift+Tab verfügbar
echo    - Game Mode: Automatisch aktiv
echo.
echo Log gespeichert: %LOG_FILE%
echo.
echo Viel Spaß beim Gaming! 🎮
echo Drücke eine beliebige Taste zum Beenden...
pause >nul

REM Fenster minimieren statt schließen (für Monitoring)
exit