# Sustituye a servidor/windows.ps1 en las pruebas: apunta lo que haría, sin tocar el equipo.
$script:Vol = 40; $script:Mic = $false; $script:Suena = $true; $script:Inicio0 = $false; $script:Rec = $false
$Diario = Join-Path $Datos 'diario.txt'
function Add-Diario([string]$t) { Add-Content -LiteralPath $Diario $t -Encoding UTF8 }
function Get-Volumen { $script:Vol }
function Set-Volumen([int]$Valor) { $script:Vol = $Valor; Add-Diario "volumen $Valor" }
function Get-MicApagado { $script:Mic }
function Switch-Mic { $script:Mic = -not $script:Mic; Add-Diario 'microfono'; $script:Mic }
function Send-Teclas([byte[]]$Teclas) { Add-Diario "teclas $($Teclas -join ',')" }
function Test-Bloqueado { Test-Path (Join-Path $Datos 'bloqueado') }
function Lock-Equipo { Add-Diario 'bloquear' }
function Test-Suspension { $true }
function Suspend-Equipo { Add-Diario 'suspender' }
function Start-Captura { Add-Diario 'captura' }
function Get-Apps { 'Calculadora', 'Spotify', 'Bloc de notas' | ForEach-Object { [pscustomobject]@{ Nombre = $_; Id = $_ } } }
function Open-App([string]$Nombre) { if ($Nombre -like 'No existe*') { return $false }; Add-Diario "app $Nombre"; $true }
function Open-Web([string]$Url) { Add-Diario "web $Url"; $true }
function Open-Programa([string]$Ruta, [string]$Argumentos) { Add-Diario "programa $Ruta [$Argumentos]"; $true }
function Save-Secreto([string]$Archivo, [string]$Texto) { Set-Content -LiteralPath $Archivo $Texto }
function Read-Secreto([string]$Archivo) { (Get-Content -LiteralPath $Archivo -Raw).Trim() }
function Test-Obs { $true }
function Invoke-Obs([string]$Peticion, [string]$ArchivoClave) { if ($Peticion -eq 'ToggleRecord') { $script:Rec = -not $script:Rec; Add-Diario 'obs' }; $script:Rec }
function Get-Arranque { $script:Inicio0 }
function Set-Arranque([bool]$Activo) { $script:Inicio0 = $Activo; Add-Diario "arranque $Activo" }
function Get-Musica { @{ titulo = 'Canción de prueba'; artista = 'Artista'; sonando = $script:Suena } }
function Invoke-Musica($Orden) { if ($Orden -eq 'pausa') { $script:Suena = -not $script:Suena }; Add-Diario "musica $Orden" }
