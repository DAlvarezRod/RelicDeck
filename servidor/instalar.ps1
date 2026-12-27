# RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez
# Licencia Apache 2.0. Consulta LICENSE y NOTICE.
#
# Da o quita el permiso para que tu red local entre al puerto del panel. No abre nada hacia internet.
param([switch]$Quitar, [switch]$Elevado, [string]$Sid)
$ErrorActionPreference = 'Stop'
$Puerto = 8780
$Regla = 'RelicDeck (red local)'
$Url = "http://+:$Puerto/"

if ($Elevado) {
  try {
    if ($Sid -notmatch '^S-1-[0-9-]+$') { throw 'Usuario no válido' }
    Get-NetFirewallRule -DisplayName $Regla -ErrorAction SilentlyContinue | Remove-NetFirewallRule
    $null = netsh http delete urlacl url=$Url
    if (-not $Quitar) {
      # El permiso es solo para tu usuario, aunque el administrador sea otra cuenta.
      $r = netsh http add urlacl url=$Url "sddl=D:(A;;GX;;;$Sid)"
      if ($LASTEXITCODE) { throw "Windows no dio el permiso: $r" }
      $null = New-NetFirewallRule -DisplayName $Regla -Direction Inbound -Action Allow -Protocol TCP -LocalPort $Puerto -Profile Private -RemoteAddress LocalSubnet
    }
    exit 0
  } catch { Write-Host "$_" -ForegroundColor Red; Read-Host 'Pulsa Enter para cerrar'; exit 1 }
}

if ($Quitar) {
  . (Join-Path $PSScriptRoot 'windows.ps1')
  Set-Arranque $false
  # Primero el vigilante, para que no vuelva a encender el panel.
  foreach ($n in 'vigilante.ps1', 'panel.ps1') {
    $r = Join-Path $PSScriptRoot $n
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($r) } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  }
}

$yo = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$arg = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevado -Sid $yo"
if ($Quitar) { $arg += ' -Quitar' }
Write-Host 'Windows va a pedir permiso de administrador, una sola vez.'
try { $p = Start-Process 'powershell.exe' -Verb RunAs -ArgumentList $arg -Wait -PassThru } catch { Write-Host 'No diste el permiso. No se cambió nada en la red.' -ForegroundColor Yellow; exit 1 }
if ($p.ExitCode) { Write-Host 'No se pudo completar.' -ForegroundColor Red; exit 1 }

if ($Quitar) { Write-Host 'Listo: quité el arranque y el permiso de red. Ya puedes borrar la carpeta.' -ForegroundColor Green; exit }
Write-Host 'Listo. Ahora abre Iniciar.cmd.' -ForegroundColor Green
if (@(Get-NetConnectionProfile -ErrorAction SilentlyContinue | Where-Object { $_.NetworkCategory -eq 'Public' }).Count) {
  Write-Host 'Aviso: Windows tiene tu red como Pública y no dejará entrar a tu dispositivo.' -ForegroundColor Yellow
  Write-Host 'Si es la red de tu casa, cámbiala a Privada en Configuración, Red e Internet.' -ForegroundColor Yellow
}
