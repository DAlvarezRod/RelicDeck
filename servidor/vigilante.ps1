# RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez
# Licencia Apache 2.0. Consulta LICENSE y NOTICE.
#
# Enciende el panel sin ventana al iniciar sesión y lo reinicia si se cierra o no responde.
$ErrorActionPreference = 'Continue'
$Raiz = Split-Path $PSScriptRoot
$Panel = Join-Path $PSScriptRoot 'panel.ps1'
$Log = Join-Path $Raiz 'panel.log'
$Notas = Join-Path $Raiz 'vigilante.log'
$Puerto = 8780

# Un solo vigilante por sesion de Windows.
$nuevo = $false
$mutex = New-Object Threading.Mutex($true, "Local\RelicDeck.Vigilante.$Puerto", [ref]$nuevo)
if (-not $nuevo) { exit }

function Add-Nota($Texto) {
  try {
    if ((Test-Path -LiteralPath $Notas) -and (Get-Item -LiteralPath $Notas).Length -gt 200KB) { Move-Item -LiteralPath $Notas (Join-Path $Raiz 'vigilante.anterior.log') -Force }
    Add-Content -LiteralPath $Notas "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $Texto" -Encoding UTF8
  } catch { }
}
function Test-Panel {
  try { (Invoke-WebRequest "http://localhost:$Puerto/salud" -UseBasicParsing -TimeoutSec 8).StatusCode -eq 200 } catch { $false }
}
function Get-Paneles {
  # Solo los PowerShell que ejecutan ESTE panel.ps1.
  @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($Panel) })
}

Add-Nota 'Vigilante encendido'
$fallos = 0
$seguidos = 0
while ($true) {
  if (Test-Panel) { $fallos = 0; $seguidos = 0; Start-Sleep -Seconds 15; continue }
  $fallos++
  $vivos = Get-Paneles
  if ($vivos.Count -and $fallos -lt 3) { Start-Sleep -Seconds 5; continue }
  if ($vivos.Count) {
    Add-Nota 'El panel no respondía: lo reinicio'
    $vivos | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Seconds 2
  } else { Add-Nota 'Panel apagado: lo enciendo' }
  # Si falla una y otra vez, espera cada vez mas, hasta un minuto.
  if ($seguidos) { Start-Sleep -Seconds ([Math]::Min(60, 5 * $seguidos)) }
  $seguidos++
  $fallos = 0
  try { if (Test-Path -LiteralPath $Log) { Move-Item -LiteralPath $Log (Join-Path $Raiz 'panel.anterior.log') -Force } } catch { }
  Start-Process 'powershell.exe' -NoNewWindow -RedirectStandardOutput $Log -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$Panel`" -NoAbrir"
  Start-Sleep -Seconds 8
}
