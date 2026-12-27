# RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez
# Licencia Apache 2.0. Consulta LICENSE y NOTICE.
Write-Host 'En OBS: Herramientas, Ajustes del servidor WebSocket, activa el servidor.'
Write-Host 'Escribe aquí la contraseña que muestra OBS. No se verá en pantalla.'
Write-Host 'Se guarda cifrada y solo la puede leer tu usuario de Windows.'
Write-Host ''
$s = Read-Host 'Contraseña de OBS' -AsSecureString
if (-not $s.Length) { Write-Host 'No escribiste nada. No cambié la contraseña.' -ForegroundColor Yellow; exit 1 }
$s | ConvertFrom-SecureString | Set-Content -LiteralPath (Join-Path (Split-Path $PSScriptRoot) 'obs.clave')
Write-Host 'Guardada.' -ForegroundColor Green
