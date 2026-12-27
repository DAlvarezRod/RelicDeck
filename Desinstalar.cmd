@echo off
title RelicDeck
cd /d "%~dp0"
set "PSModulePath="
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0servidor\instalar.ps1" -Quitar
pause
