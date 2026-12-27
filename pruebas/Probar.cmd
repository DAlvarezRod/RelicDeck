@echo off
title Pruebas de RelicDeck
cd /d "%~dp0"
set "PSModulePath="
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0probar.ps1"
pause
