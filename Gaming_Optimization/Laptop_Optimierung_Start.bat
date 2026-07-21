@echo off
:: =====================================================================
:: LAPTOP OPTIMIERUNG - START-HELFER
:: Startet Laptop_Speed_Optimization.ps1 mit Administrator-Rechten.
:: Einfach doppelklicken - die Rechte-Abfrage (UAC) mit "Ja" bestaetigen.
:: =====================================================================
title Laptop Optimierung - Start
echo.
echo  Starte Laptop-Optimierung mit Administrator-Rechten...
echo  Bitte die Windows-Abfrage (UAC) mit "Ja" bestaetigen.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','\"%~dp0Laptop_Speed_Optimization.ps1\"'"

if errorlevel 1 (
    echo.
    echo  FEHLER: Start wurde abgebrochen oder abgelehnt.
    echo  Alternative: Rechtsklick auf Laptop_Speed_Optimization.ps1
    echo  und "Mit PowerShell ausfuehren" als Administrator waehlen.
    echo.
    pause
)
exit /b 0
